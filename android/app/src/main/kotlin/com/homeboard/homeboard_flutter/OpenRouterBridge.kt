package com.homeboard.homeboard_flutter

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyInfo
import android.security.keystore.KeyProperties
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.net.URL
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.GCMParameterSpec
import javax.net.ssl.HttpsURLConnection

class OpenRouterHttpException(val diagnostics: Map<String, Any>) : Exception("OpenRouter HTTP request failed.")

/** Personal inference key: never returned to Dart, bundled, backed up or logged. */
class OpenRouterBridge(context: Context) {
    private val appContext = context.applicationContext
    private val prefs = context.getSharedPreferences("openrouter-private-v1", Context.MODE_PRIVATE)
    private val alias = "homeboard.openrouter.aes.v1"
    private val defaultModel = "nvidia/nemotron-3.5-super-vl:free"
    private val models = setOf(defaultModel)
    init {
        // Explicit user-requested model migration. Keep the same sealed key
        // and opt-in flag; migration itself never makes a network request.
        if (prefs.contains("model") && prefs.getString("model", defaultModel) != defaultModel) {
            check(prefs.edit().putString("model", defaultModel).commit()) { "Could not update the review model." }
        }
    }
    private val superVlPrompt by lazy {
        val spec = JSONObject(appContext.assets.open("prompts/super_vl_text_v3.json").bufferedReader(Charsets.UTF_8).use { it.readText() })
        val instructions = spec.getJSONArray("instructions")
        val examples = spec.getJSONArray("examples")
        (0 until instructions.length()).joinToString("\n") { instructions.getString(it) } +
            "\nExamples illustrate the contract. Extract the new input, not the examples.\n" +
            (0 until examples.length()).joinToString("\n") {
                val example = examples.getJSONObject(it)
                "INPUT: ${example.getJSONObject("input")}\nOUTPUT: ${example.getJSONObject("output")}"
            }
    }
    // Only allowlisted categories/counters cross the bridge. Never return raw
    // provider messages, headers, account identity, keys or household content.
    private fun httpFailure(connection: HttpsURLConnection, status: Int): OpenRouterHttpException {
        val details = mutableMapOf<String, Any>("status" to status)
        try {
            val text = connection.errorStream?.use { stream ->
                val bytes = java.io.ByteArrayOutputStream()
                val chunk = ByteArray(2048)
                while (bytes.size() < 16384) {
                    val n = stream.read(chunk, 0, minOf(chunk.size, 16384 - bytes.size()))
                    if (n < 0) break
                    bytes.write(chunk, 0, n)
                }
                String(bytes.toByteArray(), Charsets.UTF_8)
            } ?: ""
            val error = JSONObject(text).optJSONObject("error")
            val meta = error?.optJSONObject("metadata")
            val source = meta?.optString("limit_source") ?: ""
            if (source in setOf("openrouter_guardrail_rate_limit", "openrouter_new_account")) details["limitSource"] = source
            val message = error?.optString("message")?.lowercase() ?: ""
            val raw = meta?.optString("raw")?.lowercase() ?: ""
            details["providerRateLimited"] = status == 429 &&
                (message.contains("upstream") || raw.contains("upstream") ||
                 (meta?.optString("provider_name")?.isNotBlank() == true &&
                  (message.contains("rate limit") || raw.contains("rate limit"))))
            details["dailyRateLimited"] = status == 429 &&
                (message.contains("free-models-per-day") || message.contains("daily request limit") ||
                 message.contains("free model daily"))
        } catch (_: Exception) { /* Keep an honest unclassified HTTP failure. */ }
        connection.getHeaderField("Retry-After")?.toIntOrNull()?.takeIf { it in 1..86400 }?.let { details["retryAfterSeconds"] = it }
        connection.getHeaderField("X-Should-Retry")?.takeIf { it == "false" }?.let { details["shouldRetry"] = false }
        return OpenRouterHttpException(details)
    }
    private fun key(create: Boolean, name: String = alias): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey(name, null) as? SecretKey)?.let { return it }
        check(create) { "Re-enter your OpenRouter key in Settings." }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").run {
            init(KeyGenParameterSpec.Builder(name, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256).setRandomizedEncryptionRequired(true).build())
            generateKey()
        }
    }
    fun status(): Map<String, Any> {
        var hardware = false
        if (prefs.contains("sealed")) {
            try { hardware = (SecretKeyFactory.getInstance("AES", "AndroidKeyStore")
                .getKeySpec(key(false), KeyInfo::class.java) as KeyInfo).isInsideSecureHardware } catch (_: Exception) { }
        }
        return mapOf("configured" to prefs.contains("sealed"), "enabled" to prefs.getBoolean("enabled", false),
            "model" to (prefs.getString("model", defaultModel) ?: defaultModel), "hardwareBacked" to hardware)
    }
    fun save(secret: String, model: String, enabled: Boolean) {
        require(model in models) { "Choose a supported free model." }
        val edit = prefs.edit()
        if (secret.isNotBlank()) {
            val value = secret.trim()
            require(value.startsWith("sk-or-") && value.length in 20..512) { "Enter a valid dedicated OpenRouter key." }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.ENCRYPT_MODE, key(true)) }
            cipher.updateAAD(alias.toByteArray(Charsets.UTF_8))
            val sealed = JSONObject().put("iv", Base64.encodeToString(cipher.iv, Base64.NO_WRAP))
                .put("data", Base64.encodeToString(cipher.doFinal(value.toByteArray(Charsets.UTF_8)), Base64.NO_WRAP)).toString()
            edit.putString("sealed", sealed)
        }
        require(!enabled || secret.isNotBlank() || prefs.contains("sealed")) { "Enter an API key first." }
        check(edit.putString("model", model).putBoolean("enabled", enabled).commit()) { "Could not save AI settings." }
    }
    fun clear() {
        check(prefs.edit().remove("sealed").putBoolean("enabled", false).commit()) { "Could not remove the key." }
        KeyStore.getInstance("AndroidKeyStore").apply { load(null); deleteEntry(alias) }
    }
    private fun secret(): String {
        val stored = prefs.getString("sealed", null) ?: error("Set up OpenRouter first.")
        val j = JSONObject(stored)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply {
            init(Cipher.DECRYPT_MODE, key(false), GCMParameterSpec(128, Base64.decode(j.getString("iv"), Base64.NO_WRAP)))
        }
        cipher.updateAAD(alias.toByteArray(Charsets.UTF_8))
        return String(cipher.doFinal(Base64.decode(j.getString("data"), Base64.NO_WRAP)), Charsets.UTF_8)
    }
    fun extract(texts: List<String>, localDate: String, offsetMinutes: Int): String {
        check(prefs.getBoolean("enabled", false)) { "OpenRouter is off. You can edit the local drafts." }
        val model = prefs.getString("model", defaultModel) ?: defaultModel
        check(model in models) { "Only approved household-review models are allowed." }
        return request(texts, localDate, offsetMinutes, model)
    }
    private fun request(texts: List<String>, localDate: String, offsetMinutes: Int, model: String): String {
        require(texts.isNotEmpty() && texts.size <= 32 && texts.sumOf { it.length } <= 8000 && texts.all { it.isNotBlank() }) { "Review a smaller set of passages." }
        require(Regex("20\\d\\d-\\d{2}-\\d{2}").matches(localDate) && offsetMinutes in -840..840) { "Invalid local date context." }
        check(model in models && model.endsWith(":free")) { "Only approved free models are allowed." }
        val token = secret()
        // Local caps bound this app, not other clients or the provider's billing.
        val day = java.time.LocalDate.now(java.time.ZoneOffset.UTC).toString()
        val minute = System.currentTimeMillis() / 60000
        val count = if (prefs.getString("day", "") == day) prefs.getInt("dayCount", 0) else 0
        val recent = if (prefs.getLong("minute", -1) == minute) prefs.getInt("minuteCount", 0) else 0
        check(count < 40 && recent < 5) { "HomeBoard AI request limit reached. Your drafts are kept." }
        check(prefs.edit().putString("day", day).putInt("dayCount", count + 1)
            .putLong("minute", minute).putInt("minuteCount", recent + 1).commit()) { "Could not record the request limit." }
        val nullableInt = JSONObject().put("type", JSONArray(listOf("integer", "null")))
        val fields = JSONObject().put("source_index", JSONObject().put("type", "integer").put("minimum", 0).put("maximum", texts.lastIndex))
            .put("kind", JSONObject().put("type", "string").put("enum", JSONArray(listOf("event", "task", "grocery", "note", "unknown"))))
            .put("title", JSONObject().put("type", "string"))
            .put("date", JSONObject().put("type", JSONArray(listOf("string", "null"))))
            .put("start", nullableInt).put("end", JSONObject(nullableInt.toString()))
            .put("all_day", JSONObject().put("type", "boolean"))
            .put("groceries", JSONObject().put("type", "array").put("items", JSONObject().put("type", "string")))
        val itemSchema = JSONObject().put("type", "object").put("additionalProperties", false).put("properties", fields)
            .put("required", JSONArray(listOf("source_index", "kind", "title", "date", "start", "end", "all_day", "groceries")))
        val schema = JSONObject().put("type", "object").put("additionalProperties", false)
            .put("properties", JSONObject().put("items", JSONObject().put("type", "array").put("items", itemSchema)))
            .put("required", JSONArray(listOf("items")))
        val input = JSONObject().put("local_date", localDate).put("utc_offset_minutes", offsetMinutes)
            .put("passages", JSONArray(texts.mapIndexed { i, text -> JSONObject().put("source_index", i).put("text", text) }))
        val messages = JSONArray(listOf(
            JSONObject().put("role", "system").put("content", superVlPrompt),
            JSONObject().put("role", "user").put("content", input.toString())
        ))
        val body = JSONObject().put("model", model).put("temperature", 0).put("max_tokens", 4096)
            .put("messages", messages)
            .put("response_format", JSONObject().put("type", "json_schema").put("json_schema",
                JSONObject().put("name", "homeboard_drafts").put("strict", true).put("schema", schema)))
            .put("reasoning", JSONObject().put("enabled", false))
            .put("provider", JSONObject().put("require_parameters", true).put("allow_fallbacks", false)
                .put("max_price", JSONObject().put("prompt", 0).put("completion", 0)))
        val connection = URL("https://openrouter.ai/api/v1/chat/completions").openConnection() as HttpsURLConnection
        try {
            connection.instanceFollowRedirects = false
            connection.requestMethod = "POST"; connection.connectTimeout = 10000; connection.readTimeout = 35000; connection.doOutput = true
            connection.setRequestProperty("Content-Type", "application/json")
            connection.setRequestProperty("Authorization", "Bearer $token")
            connection.outputStream.use { it.write(body.toString().toByteArray(Charsets.UTF_8)) }
            val status = connection.responseCode
            if (status != 200) throw httpFailure(connection, status)
            val buffer = java.io.ByteArrayOutputStream()
            connection.inputStream.use { stream -> val chunk = ByteArray(8192); while(true) { val n = stream.read(chunk); if(n < 0) break; check(buffer.size() + n <= 131072) { "AI response too large." };buffer.write(chunk, 0, n) } }
            val response = JSONObject(String(buffer.toByteArray(), Charsets.UTF_8))
            val choice = response.getJSONArray("choices").getJSONObject(0)
            check(choice.optString("finish_reason") == "stop") { "AI response was incomplete. Your local drafts are kept." }
            return choice.getJSONObject("message").getString("content")
        } finally { connection.disconnect() }
    }
}
