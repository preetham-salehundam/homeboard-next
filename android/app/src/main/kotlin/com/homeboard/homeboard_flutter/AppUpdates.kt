package com.homeboard.homeboard_flutter

import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.StatFs
import android.os.SystemClock
import android.provider.Settings
import androidx.core.content.FileProvider
import org.json.JSONObject
import java.io.File
import java.net.URI
import java.net.URL
import java.security.MessageDigest
import java.util.zip.ZipFile
import javax.net.ssl.HttpsURLConnection

class UpdateFileProvider : FileProvider()

/** Public GitHub releases only. No account token, board data or arbitrary URLs. */
class AppUpdates(private val context: Context) {
    @Volatile private var cancelled = false
    fun cancelDownload() { cancelled = true }
    private val defaultRepo = "preetham-salehundam/homeboard-next"
    private val prefs = context.getSharedPreferences("github-updates-v1", Context.MODE_PRIVATE)
    private val folder get() = File(context.cacheDir, "homeboard-updates").apply { mkdirs() }
    private val readyFile get() = File(folder, "ready.apk")
    private val maxApk = 200L * 1024 * 1024
    private val day = 24L * 60 * 60 * 1000
    private fun installed() = context.packageManager.getPackageInfo(context.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
    private fun candidate() = prefs.getString("candidate", null)?.let { JSONObject(it) }
    private fun commit(edit: android.content.SharedPreferences.Editor) {
        check(edit.commit()) { "Could not save update settings." }
    }
    private fun forgetDownload() {
        readyFile.delete()
        File(folder, "download.part").delete()
        commit(prefs.edit().remove("readyDigest").remove("readyRepo"))
    }
    fun status(): Map<String, Any> {
        val current = installed()
        var release = candidate()
        if (release != null && !UpdatePolicy.newer(release.getString("version"), current.versionName ?: "0.0.0")) {
            forgetDownload()
            commit(prefs.edit().remove("candidate"))
            release = null
        }
        val repo = prefs.getString("repo", defaultRepo) ?: defaultRepo
        val result = mutableMapOf<String, Any>(
            "repository" to repo, "automatic" to prefs.getBoolean("automatic", false),
            "installedVersion" to (current.versionName ?: "unknown"), "installedCode" to current.longVersionCode,
            "lastAttempt" to prefs.getLong("lastAttempt", 0), "lastSuccess" to prefs.getLong("lastSuccess", 0),
            "message" to (prefs.getString("message", "") ?: ""),
            "canInstall" to context.packageManager.canRequestPackageInstalls(), "ready" to false
        )
        release?.let {
            result["availableVersion"] = it.getString("version")
            result["notes"] = it.optString("notes")
            result["bytes"] = it.getLong("bytes")
            result["ready"] = readyFile.isFile && prefs.getString("readyRepo", "") == repo && prefs.getString("readyDigest", "") == it.getString("sha256")
        }
        return result
    }
    fun save(repository: String, automatic: Boolean): Map<String, Any> {
        val repo = if (repository.trim().isEmpty()) "" else UpdatePolicy.repository(repository)
        require(repo.isNotEmpty() || !automatic) { "Set a public GitHub repository before enabling daily checks." }
        if (repo != prefs.getString("repo", defaultRepo)) {
            forgetDownload()
            commit(prefs.edit().remove("candidate").remove("lastAttempt").remove("lastSuccess").remove("message"))
        }
        commit(prefs.edit().putString("repo", repo).putBoolean("automatic", automatic))
        return status()
    }
    fun check(automatic: Boolean = false): Map<String, Any> {
        val repo = prefs.getString("repo", defaultRepo) ?: defaultRepo
        if (repo.isEmpty()) return status()
        UpdatePolicy.repository(repo)
        val now = System.currentTimeMillis()
        if (automatic && (!prefs.getBoolean("automatic", false) || now - prefs.getLong("lastAttempt", 0) in 0 until day)) return status()
        if (!automatic && now - prefs.getLong("lastAttempt", 0) in 0 until 30000) {
            throw IllegalStateException("Please wait 30 seconds between update checks.")
        }
        commit(prefs.edit().putLong("lastAttempt", now))
        val connection = URL("https://api.github.com/repos/$repo/releases/latest").openConnection() as HttpsURLConnection
        try {
            connection.instanceFollowRedirects = false
            connection.connectTimeout = 10000; connection.readTimeout = 20000
            connection.setRequestProperty("Accept", "application/vnd.github+json")
            connection.setRequestProperty("User-Agent", "HomeBoard-Next-Updater")
            val code = connection.responseCode
            check(code == 200) {
                when (code) {
                    404 -> "No public stable release found. Check the repository name and publish a release with its signed ARM32 APK. Private repositories need a public releases repository."
                    403, 429 -> "GitHub is limiting update checks. Try again later."
                    301, 302, 307, 308 -> "This GitHub repository moved. Update the repository setting."
                    else -> "GitHub update check failed (HTTP $code). Try again later."
                }
            }
            val json = connection.inputStream.use { stream ->
                val out = java.io.ByteArrayOutputStream(); val bytes = ByteArray(8192)
                while (true) { val count = stream.read(bytes); if (count < 0) break; check(out.size() + count <= 2 * 1024 * 1024) { "GitHub release response is too large." }; out.write(bytes, 0, count) }
                JSONObject(String(out.toByteArray(), Charsets.UTF_8))
            }
            require(!json.getBoolean("draft") && !json.getBoolean("prerelease")) { "Only published stable releases are supported." }
            val version = UpdatePolicy.version(json.getString("tag_name"))
            if (!UpdatePolicy.newer(version, installed().versionName ?: "0.0.0")) {
                forgetDownload()
                val ahead = UpdatePolicy.newer(installed().versionName ?: "0.0.0", version)
                val message = if (ahead) "Installed build is newer than the latest published release ($version)." else "You are up to date. Latest stable release: $version."
                commit(prefs.edit().remove("candidate").putLong("lastSuccess", now).putString("message", message))
                return status()
            }
            val assets = json.getJSONArray("assets")
            require(assets.length() <= 200) { "Release has too many assets." }
            val name = "HomeBoard-Next-$version-armv7.apk"
            val matches = (0 until assets.length()).map { assets.getJSONObject(it) }.filter { it.optString("name") == name }
            require(matches.size == 1) { "The release needs exactly one signed $name asset." }
            val asset = matches.single()
            val url = asset.getString("browser_download_url")
            UpdatePolicy.download(url, repo, version)
            val bytes = asset.getLong("size")
            require(asset.optString("state") == "uploaded" && bytes in 1..maxApk) { "Release APK is incomplete or too large." }
            val digest = UpdatePolicy.digest(asset.getString("digest"))
            val next = JSONObject().put("version", version).put("url", url).put("bytes", bytes).put("sha256", digest).put("notes", json.optString("body").take(6000))
            if (candidate()?.optString("sha256") != digest) forgetDownload()
            commit(prefs.edit().putString("candidate", next.toString()).putLong("lastSuccess", now).putString("message", "Version $version is available."))
            return status()
        } catch (e: Exception) {
            val message = if (e is IllegalArgumentException || e is IllegalStateException) e.message ?: "Update check failed." else "Could not check GitHub releases. Check the connection and release assets."
            commit(prefs.edit().putString("message", message))
            throw IllegalStateException(message)
        } finally { connection.disconnect() }
    }
    fun download(): Map<String, Any> {
        cancelled = false
        val release = candidate() ?: error("Check for a newer release first.")
        val repo = prefs.getString("repo", defaultRepo) ?: defaultRepo
        var address = release.getString("url")
        UpdatePolicy.download(address, repo, release.getString("version"))
        require(StatFs(folder.path).availableBytes > release.getLong("bytes") + 50L * 1024 * 1024) { "Not enough free space for this update." }
        forgetDownload()
        val partial = File(folder, "download.part")
        val deadline = SystemClock.elapsedRealtime() + 180000
        try {
            var complete = false
            for (hop in 0..5) {
                UpdatePolicy.redirect(address)
                val connection = URL(address).openConnection() as HttpsURLConnection
                try {
                    check(SystemClock.elapsedRealtime() < deadline) { "Update download timed out." }
                    check(!cancelled && !Thread.currentThread().isInterrupted) { "Download canceled." }
                    connection.instanceFollowRedirects = false
                    connection.connectTimeout = 10000; connection.readTimeout = 30000
                    connection.setRequestProperty("User-Agent", "HomeBoard-Next-Updater")
                    val code = connection.responseCode
                    if (code in listOf(301, 302, 303, 307, 308)) {
                        require(hop < 5) { "Too many GitHub download redirects." }
                        val location = connection.getHeaderField("Location") ?: error("GitHub download redirect is missing.")
                        address = URI(address).resolve(location).toString()
                        UpdatePolicy.redirect(address)
                        continue
                    }
                    check(code == 200) { "APK download failed (HTTP $code)." }
                    var total = 0L
                    connection.inputStream.use { input -> partial.outputStream().use { output ->
                        val buffer = ByteArray(65536)
                        while (true) {
                            check(SystemClock.elapsedRealtime() < deadline) { "Update download timed out." }
                            check(!cancelled && !Thread.currentThread().isInterrupted) { "Download canceled." }
                            val count = input.read(buffer); if (count < 0) break
                            check(!cancelled && !Thread.currentThread().isInterrupted) { "Download canceled." }
                            total += count
                            require(total <= release.getLong("bytes") && total <= maxApk) { "Update download exceeds its declared size." }
                            output.write(buffer, 0, count)
                        }
                    } }
                    check(!cancelled) { "Download canceled." }
                    require(total == release.getLong("bytes")) { "APK download was incomplete." }
                    validate(partial, release)
                    check(partial.renameTo(readyFile)) { "Could not keep the verified update." }
                    commit(prefs.edit().putString("readyDigest", release.getString("sha256")).putString("readyRepo", repo))
                    complete = true
                    break
                } finally { connection.disconnect() }
            }
            check(complete) { "GitHub did not provide the release APK." }
            return status()
        } finally { partial.delete() }
    }
    private fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it.toInt() and 255) }
    private fun signers(info: PackageInfo): Set<String> = info.signingInfo?.apkContentsSigners?.map { hex(MessageDigest.getInstance("SHA-256").digest(it.toByteArray())) }?.toSet() ?: emptySet()
    private fun validate(file: File, release: JSONObject) {
        val hash = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { stream -> val bytes = ByteArray(65536); while (true) { val n = stream.read(bytes); if (n < 0) break; hash.update(bytes, 0, n) } }
        require(hex(hash.digest()) == release.getString("sha256")) { "APK checksum does not match the GitHub release." }
        val archive = context.packageManager.getPackageArchiveInfo(file.path, PackageManager.GET_SIGNING_CERTIFICATES) ?: error("Downloaded file is not a readable signed Android APK.")
        val libraries = ZipFile(file).use { zip -> zip.entries().asSequence().map { it.name }.filter { it.startsWith("lib/") && it.endsWith(".so") }.toSet() }
        val current = installed()
        UpdatePolicy.archive(archive.packageName, archive.versionName ?: "", archive.longVersionCode, archive.applicationInfo?.minSdkVersion ?: Int.MAX_VALUE,
            signers(archive), libraries, release.getString("version"), current.longVersionCode, Build.VERSION.SDK_INT, signers(current))
    }
    fun installerIntent(): Intent {
        require(context.packageManager.canRequestPackageInstalls()) { "Allow HomeBoard Next to install updates in Android settings first." }
        val release = candidate() ?: error("Check for a newer release first.")
        require(status()["ready"] == true) { "Download the update first." }
        validate(readyFile, release)
        // An unreadable/missing backup destination blocks installation rather
        // than falsely reporting protection. This snapshot excludes credentials.
        val board = File(context.filesDir,"board-v1.json")
        if(synchronized(BoardFileAccess.lock){board.exists()||File(board.path+".bak").exists()})BoardBackups(context).create("before-update")
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.updates", readyFile)
        // Android verifies the APK signature and asks the user before installing.
        return Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
    }
    fun permissionIntent() = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${context.packageName}"))
}
