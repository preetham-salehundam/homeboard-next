package com.homeboard.homeboard_flutter

import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.net.Uri
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import android.util.AtomicFile
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.InputStream
import java.security.DigestOutputStream
import java.security.MessageDigest
import java.time.Instant
import java.util.UUID
import java.util.zip.ZipEntry
import java.util.zip.ZipFile
import java.util.zip.ZipOutputStream

object BoardFileAccess { val lock = Any(); val backupLock = Any() }

/** Household archives stay in a user-selected SAF folder, never cloud/source. */
class BoardBackups(private val context: Context) {
    private val prefs = context.getSharedPreferences("board-backups-v1", Context.MODE_PRIVATE)
    private val resolver get() = context.contentResolver
    private val boardFile get() = AtomicFile(File(context.filesDir, "board-v1.json"))
    private val photoRoot get() = File(context.filesDir, "photos").apply { mkdirs() }.canonicalFile
    private val staged = mutableMapOf<String, List<File>>()
    private val maxArchive = 544L * 1024 * 1024
    private val maxPhoto = 30L * 1024 * 1024
    private fun commit(edit: android.content.SharedPreferences.Editor) { check(edit.commit()) { "Could not save backup settings." } }
    private fun validPhoto(file: File): Boolean {
        val info=BitmapFactory.Options().apply{inJustDecodeBounds=true};BitmapFactory.decodeFile(file.path,info)
        return info.outWidth>0 && info.outHeight>0 && info.outWidth.toLong()*info.outHeight<=40000000L
    }
    fun status(): Map<String, Any> = mapOf("configured" to prefs.contains("folder"), "folder" to (prefs.getString("name", "") ?: ""),
        "automatic" to prefs.getBoolean("automatic", true), "lastBackup" to prefs.getLong("lastBackup", 0),
        "lastFile" to (prefs.getString("lastFile", "") ?: ""), "error" to (prefs.getString("error", "") ?: ""))
    fun chooseFolder(uri: Uri, flags: Int): Map<String, Any> {
        require(uri.authority in setOf("com.android.externalstorage.documents", "com.android.providers.downloads.documents")) { "Choose a local display or USB folder, not a cloud provider." }
        val access = flags and (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
        require(access and Intent.FLAG_GRANT_WRITE_URI_PERMISSION != 0) { "Choose a writable display or USB folder." }
        resolver.takePersistableUriPermission(uri, access)
        val document = DocumentsContract.buildDocumentUriUsingTree(uri, DocumentsContract.getTreeDocumentId(uri))
        val name = resolver.query(document, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { if (it.moveToFirst()) it.getString(0) else null } ?: "Selected backup folder"
        val edit=prefs.edit().putString("folder", uri.toString()).putString("name", name).remove("error")
        if(prefs.getString("folder",null)!=uri.toString())edit.remove("history") // Old folders/archives stay untouched.
        commit(edit)
        return status()
    }
    fun automatic(enabled: Boolean): Map<String, Any> { commit(prefs.edit().putBoolean("automatic", enabled));return status() }
    fun daily(): Map<String, Any> {
        val elapsed = System.currentTimeMillis() - prefs.getLong("lastAttempt", 0)
        if (!prefs.contains("folder") || !prefs.getBoolean("automatic", true) || elapsed in 0 until 86400000L || !boardFile.baseFile.exists()) return status()
        try { create("daily") } catch (_: Exception) { /* Status stores failure; no dashboard/photo overlay. */ }
        return status()
    }
    private fun bytes(stream: InputStream, maximum: Long): ByteArray = stream.use {
        val out = java.io.ByteArrayOutputStream(); val chunk = ByteArray(65536)
        while (true) { val n = it.read(chunk); if (n < 0) break; require(out.size().toLong() + n <= maximum) { "Backup entry is too large." };out.write(chunk, 0, n) }
        out.toByteArray()
    }
    private fun hex(value: ByteArray) = value.joinToString("") { "%02x".format(it.toInt() and 255) }
    private fun hash(stream: InputStream): String = stream.use { val digest = MessageDigest.getInstance("SHA-256");val chunk = ByteArray(65536);var total = 0L;while(true){val n=it.read(chunk);if(n<0)break;total+=n;require(total<=maxArchive){"Backup file is too large."};digest.update(chunk,0,n)};hex(digest.digest()) }
    fun create(kind: String, snapshot: String? = null): Map<String, Any> = synchronized(BoardFileAccess.backupLock) { createLocked(kind, snapshot) }
    private fun createLocked(kind: String, snapshot: String?): Map<String, Any> {
        require(kind in setOf("manual", "daily", "before-update", "before-restore"))
        val folder = prefs.getString("folder", null) ?: error("Choose a backup folder in Settings > Backups first.")
        commit(prefs.edit().putLong("lastAttempt", System.currentTimeMillis()))
        var outputUri: Uri? = null
        var completed = false
        try {
            val raw = snapshot ?: synchronized(BoardFileAccess.lock) { String(boardFile.readFully(), Charsets.UTF_8) }
            require(raw.toByteArray(Charsets.UTF_8).size <= 8000000) { "Board snapshot is too large." }
            val board = JSONObject(raw)
            val allowed = setOf("schema","revision","events","items","strokes","inkReview","photos","palette","photoWall","photoIntervalSeconds","photoFit","listDensity","layouts")
            require(board.getInt("schema") == 1 && board.keys().asSequence().all { it in allowed }) { "Unsupported board snapshot." }
            val sources = board.getJSONArray("photos")
            require(sources.length() <= 1000) { "Too many photos for one backup." }
            val photos = (0 until sources.length()).map { index ->
                File(sources.getString(index)).canonicalFile.also { file ->
                    require(file.parentFile == photoRoot && file.name.matches(Regex("[a-fA-F0-9-]+\\.img")) && file.isFile && file.length() <= maxPhoto) { "A photo is missing or outside the app photo store. Nothing was omitted." }
                    require(validPhoto(file)){"A photo is invalid or exceeds the 40 megapixel restore limit. Nothing was omitted."}
                }
            }
            require(photos.sumOf { it.length() } <= 512L * 1024 * 1024) { "Photos exceed the 512 MiB backup limit. Nothing was omitted." }
            val photoNames = photos.indices.map { "photos/$it.img" }
            board.put("photos", JSONArray(photoNames))
            val boardBytes = board.toString().toByteArray(Charsets.UTF_8)
            val manifest = JSONObject().put("format", "homeboard-backup").put("version", 1).put("createdAt", Instant.now().toString()).put("files", JSONObject())
            val name = "HomeBoard-$kind-${System.currentTimeMillis()}-${UUID.randomUUID().toString().take(8)}.hbbackup"
            val tree = Uri.parse(folder)
            val parent = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
            outputUri = DocumentsContract.createDocument(resolver, parent, "application/zip", name) ?: error("Backup folder could not create a file.")
            val archiveDigest = MessageDigest.getInstance("SHA-256")
            val output = resolver.openOutputStream(outputUri, "w") ?: error("Backup folder is not writable.")
            ZipOutputStream(DigestOutputStream(output, archiveDigest)).use { zip ->
                fun entry(path: String, input: InputStream) {
                    val digest = MessageDigest.getInstance("SHA-256");var count = 0L
                    zip.putNextEntry(ZipEntry(path))
                    input.use { val chunk = ByteArray(65536);while(true){val n=it.read(chunk);if(n<0)break;count+=n;require(count <= if(path=="board.json")8000000 else maxPhoto){"Backup entry exceeded its size limit."};digest.update(chunk,0,n);zip.write(chunk,0,n)} }
                    zip.closeEntry()
                    manifest.getJSONObject("files").put(path, JSONObject().put("bytes", count).put("sha256", hex(digest.digest())))
                }
                entry("board.json", boardBytes.inputStream())
                photos.forEachIndexed { index, file -> entry(photoNames[index], file.inputStream()) }
                zip.putNextEntry(ZipEntry("manifest.json"));zip.write(manifest.toString().toByteArray(Charsets.UTF_8));zip.closeEntry()
            }
            val expected = hex(archiveDigest.digest())
            require(hash(resolver.openInputStream(outputUri) ?: error("Backup read-back failed.")) == expected) { "Backup verification failed. Current data is unchanged." }
            completed = true
            val history = JSONArray(prefs.getString("history", "[]"))
            if(kind!="manual")history.put(JSONObject().put("uri", outputUri.toString()).put("kind", kind))
            val kept = JSONArray();val matching=(0 until history.length()).filter{history.getJSONObject(it).optString("kind")==kind}
            val remove=if(kind=="daily" || kind=="before-update" || kind=="before-restore")matching.dropLast(if(kind=="daily")14 else 5).toSet() else emptySet()
            for(i in 0 until history.length()) { val record=history.getJSONObject(i);if(i in remove){try{DocumentsContract.deleteDocument(resolver,Uri.parse(record.getString("uri")))}catch(_:Exception){kept.put(record)}}else kept.put(record) }
            commit(prefs.edit().putString("history", kept.toString()).putLong("lastBackup",System.currentTimeMillis()).putString("lastFile",name).remove("error"))
            return status()
        } catch (_: Exception) {
            if(!completed)outputUri?.let { try { DocumentsContract.deleteDocument(resolver, it) } catch (_: Exception) {} }
            val message="Backup could not be completed. Check the selected folder, free space and all photo files. Current data is kept."
            commit(prefs.edit().putString("error",message));throw IllegalStateException(message)
        }
    }
    fun prepareRestore(uri: Uri): Map<String, Any> {
        val archive = File.createTempFile("restore-", ".zip", context.cacheDir)
        val imported = mutableListOf<File>()
        try {
            resolver.openInputStream(uri)?.use { input -> archive.outputStream().use { output -> val chunk=ByteArray(65536);var total=0L;while(true){val n=input.read(chunk);if(n<0)break;total+=n;require(total<=maxArchive){"Backup archive is too large."};output.write(chunk,0,n)} } } ?: error("Backup file could not open.")
            return ZipFile(archive).use { zip ->
                val entries=zip.entries().asSequence().toList();require(entries.size<=1002 && entries.map{it.name}.toSet().size==entries.size){"Invalid backup entries."}
                val manifest=JSONObject(String(bytes(zip.getInputStream(zip.getEntry("manifest.json")?:error("Missing backup manifest.")),256*1024),Charsets.UTF_8))
                require(manifest.getString("format")=="homeboard-backup" && manifest.getInt("version")==1){"Unsupported backup format."}
                val files=manifest.getJSONObject("files")
                require(entries.map{it.name}.toSet()==files.keys().asSequence().toSet()+"manifest.json"){"Unexpected backup files."}
                fun read(path:String,maximum:Long,output:File?=null):ByteArray? {
                    val meta=files.getJSONObject(path);val entry=zip.getEntry(path)?:error("Missing backup file.")
                    require(!entry.isDirectory && meta.getLong("bytes") in 0..maximum){"Invalid backup size."}
                    val digest=MessageDigest.getInstance("SHA-256");var total=0L
                    val memory=if(output==null)java.io.ByteArrayOutputStream()else null
                    val destination=output?.outputStream()?:memory!!
                    destination.use { target -> zip.getInputStream(entry).use { input ->val chunk=ByteArray(65536);while(true){val n=input.read(chunk);if(n<0)break;total+=n;require(total<=maximum && total<=meta.getLong("bytes")){"Backup entry is too large."};digest.update(chunk,0,n);target.write(chunk,0,n)} } }
                    require(total==meta.getLong("bytes") && hex(digest.digest())==meta.getString("sha256")){"Backup checksum failed."}
                    return memory?.toByteArray()
                }
                val board=JSONObject(String(read("board.json",8000000)!!,Charsets.UTF_8))
                val photos=board.getJSONArray("photos");require(photos.length()<=1000){"Too many backup photos."}
                val expected=(0 until photos.length()).map{"photos/$it.img"}
                BackupPolicy.entries(entries.map{it.name},files.keys().asSequence().toSet(),(0 until photos.length()).map{photos.getString(it)})
                require((0 until photos.length()).map{photos.getString(it)}==expected && files.keys().asSequence().toSet()==expected.toSet()+"board.json"){"Invalid photo paths in backup."}
                require(expected.sumOf{files.getJSONObject(it).getLong("bytes")}<=512L*1024*1024){"Backup photos are too large."}
                val paths=expected.map { path ->
                    val file=File(photoRoot,"${UUID.randomUUID()}.img");imported.add(file);read(path,maxPhoto,file)
                    require(validPhoto(file)){"Invalid or oversized backup photo."};file.path
                }
                board.put("photos",JSONArray(paths))
                val token=UUID.randomUUID().toString();staged[token]=imported.toList()
                mapOf("json" to board.toString(),"token" to token)
            }
        } catch (_:Exception) { imported.forEach{it.delete()};throw IllegalStateException("Backup is incomplete, damaged or unsupported. Current data is unchanged.") }
        finally { archive.delete() }
    }
    fun finishRestore(token: String, keep: Boolean) {
        val photos=staged.remove(token)?:return
        if(!keep) {
            val used=try { val current=synchronized(BoardFileAccess.lock){JSONObject(String(boardFile.readFully(),Charsets.UTF_8))}.getJSONArray("photos");(0 until current.length()).map{current.getString(it)}.toSet() }catch(_:Exception){return}
            photos.filter{it.path !in used}.forEach{it.delete()}
        }
    }
}
