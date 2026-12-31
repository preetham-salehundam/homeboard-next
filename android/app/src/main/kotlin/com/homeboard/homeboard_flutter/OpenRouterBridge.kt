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
    private val defaultModel = "moonshotai/kimi-k3.2-flash"
    private val models = setOf(defaultModel)
    init {
        // Explicit user-requested model migration. Keep the same sealed key
        // and opt-in flag; migration itself never makes a network request.
        if (prefs.contains("model") && prefs.getString("model", defaultModel) != defaultModel) {
            check(prefs.edit().putString("model", defaultModel).commit()) { "Could not update the review model." }
        }
    }
    private val kimiPrompt by lazy {
        JSONObject(appContext.assets.open("prompts/kimi_review_v2.json").bufferedReader(Charsets.UTF_8).use { it.readText() }).getString("system")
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
        require(model in models) { "Choose the supported Kimi model." }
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
    private fun enabled() {
        check(prefs.getBoolean("enabled", false)) { "OpenRouter is off. You can edit local drafts." }
        check(prefs.getString("model", defaultModel) == defaultModel) { "Choose Kimi in settings." }
    }
    fun extract(texts: List<String>, localDate: String, offsetMinutes: Int, localTimeMinutes: Int): String {
        enabled()
        require(texts.isNotEmpty() && texts.size <= 32 && texts.sumOf { it.length } <= 8000 && texts.all { it.isNotBlank() }) { "Review a smaller set of passages." }
        val input = context(localDate, offsetMinutes, localTimeMinutes).put("passages", JSONArray(texts.mapIndexed { i, text -> JSONObject().put("source_index", i).put("text", text) }))
        val messages = JSONArray().put(JSONObject().put("role", "system").put("content", kimiPrompt + "\nFor this TEXT request use the supplied passage indexes/text as source; do not invent visual content. Return items only, without a passages field."))
            .put(JSONObject().put("role", "user").put("content", input.toString()))
        return send(messages, schema(false, texts.lastIndex))
    }
    fun extractImage(png: ByteArray, localDate: String, offsetMinutes: Int, localTimeMinutes: Int): String {
        enabled()
        require(png.size in 32..3145728 && png.take(8).toByteArray().contentEquals(byteArrayOf(-119,80,78,71,13,10,26,10))) { "Choose a smaller valid handwriting image." }
        val bounds = android.graphics.BitmapFactory.Options().apply { inJustDecodeBounds = true }
        android.graphics.BitmapFactory.decodeByteArray(png, 0, png.size, bounds)
        require(bounds.outWidth in 1..1536 && bounds.outHeight in 1..1536 && bounds.outWidth.toLong()*bounds.outHeight <= 2359296) { "Handwriting image dimensions are invalid." }
        val decoded = android.graphics.BitmapFactory.decodeByteArray(png,0,png.size) ?: error("Handwriting image could not be decoded.")
        decoded.recycle()
        val content = JSONArray().put(JSONObject().put("type", "text").put("text", context(localDate, offsetMinutes, localTimeMinutes).toString() + " Read the handwriting image and propose actions. Never execute anything."))
            .put(JSONObject().put("type", "image_url").put("image_url", JSONObject().put("url", "data:image/png;base64," + Base64.encodeToString(png, Base64.NO_WRAP))))
        val messages = JSONArray().put(JSONObject().put("role", "system").put("content", kimiPrompt))
            .put(JSONObject().put("role", "user").put("content", content))
        return send(messages, schema(true, 31))
    }
    private fun context(date: String, offset: Int, localTimeMinutes: Int): JSONObject {
        require(Regex("20\\d\\d-\\d{2}-\\d{2}").matches(date) && offset in -840..840) { "Invalid local date context." }
        require(localTimeMinutes in 0..1439) { "Invalid local clock context." }
        val parsed = java.time.LocalDate.parse(date)
        require(parsed.year in 2000..2100) { "Invalid local date context." }
        val zone = java.util.TimeZone.getDefault()
        val label = zone.getDisplayName(zone.inDaylightTime(java.util.Date()), java.util.TimeZone.SHORT, java.util.Locale.US)
        return JSONObject().put("local_date", date).put("utc_offset_minutes", offset).put("time_zone", zone.id).put("zone_label", label).put("local_time_minutes",localTimeMinutes).put("local_time",String.format(java.util.Locale.US,"%02d:%02d",localTimeMinutes/60,localTimeMinutes%60)).put("default_duration_minutes",60)
            .put("time_rule", "All output times are local civil time in this zone; do not shift clock values to UTC.")
    }
    private fun schema(image: Boolean, lastIndex: Int): JSONObject {
        fun integer() = JSONObject().put("type", JSONArray(listOf("integer", "null")))
        val fields = JSONObject().put("source_index", JSONObject().put("type", "integer").put("minimum", 0).put("maximum", lastIndex))
            .put("kind", JSONObject().put("type", "string").put("enum", JSONArray(listOf("event", "task", "grocery", "note", "unknown"))))
            .put("title", JSONObject().put("type", "string")).put("date", JSONObject().put("type", JSONArray(listOf("string", "null"))))
            .put("start", integer()).put("end", integer()).put("all_day", JSONObject().put("type", "boolean"))
            .put("groceries", JSONObject().put("type", "array").put("items", JSONObject().put("type", "string")))
        fun obj(properties: JSONObject) = JSONObject().put("type", "object").put("additionalProperties", false).put("properties", properties).put("required", properties.names())
        val properties = JSONObject()
        if(image) properties.put("passages", JSONObject().put("type", "array").put("items", obj(JSONObject()
            .put("source_index", JSONObject().put("type", "integer").put("minimum",0).put("maximum",31)).put("text",JSONObject().put("type","string")))))
        properties.put("items", JSONObject().put("type", "array").put("items", obj(fields)))
        return obj(properties)
    }
    private fun send(messages: JSONArray, schema: JSONObject): String {
        val token = secret()
        val day = java.time.LocalDate.now(java.time.ZoneOffset.UTC).toString()
        val minute = System.currentTimeMillis() / 60000
        val count = if (prefs.getString("day", "") == day) prefs.getInt("dayCount", 0) else 0
        val recent = if (prefs.getLong("minute", -1) == minute) prefs.getInt("minuteCount", 0) else 0
        check(count < 40 && recent < 5) { "HomeBoard AI request limit reached. Your drafts are kept." }
        check(prefs.edit().putString("day", day).putInt("dayCount", count + 1).putLong("minute", minute).putInt("minuteCount", recent + 1).commit()) { "Could not record the request limit." }
        val body = JSONObject().put("model", defaultModel).put("max_tokens",4096).put("messages",messages)
            .put("response_format",JSONObject().put("type","json_schema").put("json_schema",JSONObject().put("name","homeboard_drafts").put("strict",true).put("schema",schema)))
            .put("reasoning",JSONObject().put("effort","low").put("exclude",true))
            .put("provider",JSONObject().put("require_parameters",true).put("allow_fallbacks",false).put("max_price",JSONObject().put("prompt",0.30).put("completion",1.20)))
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
