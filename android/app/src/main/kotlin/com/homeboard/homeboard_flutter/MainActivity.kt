package com.homeboard.homeboard_flutter

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Bundle
import android.provider.Settings
import android.util.AtomicFile
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.File
import java.util.UUID
import java.util.concurrent.Executors
import com.google.mlkit.common.model.DownloadConditions
import com.google.mlkit.common.model.RemoteModelManager
import com.google.mlkit.vision.digitalink.recognition.*

class MainActivity: FlutterActivity() {
    private val worker=Executors.newSingleThreadExecutor()
    private val aiWorker=Executors.newSingleThreadExecutor()
    private val updateWorker=Executors.newSingleThreadExecutor()
    private val updates by lazy { AppUpdates(applicationContext) }
    private val backups by lazy { BoardBackups(applicationContext) }
    private var backupPicker:MethodChannel.Result?=null
    private val ai by lazy { OpenRouterBridge(this) }
    private val store by lazy { AtomicFile(File(filesDir,"board-v1.json")) }
    private var photoResult:MethodChannel.Result?=null
    override fun onCreate(state:Bundle?) { super.onCreate(state);window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON) }
    override fun configureFlutterEngine(engine:FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger,"com.homeboard.flutter/device").setMethodCallHandler { call,result ->
            when(call.method) {
                "backupStatus", "backupAutomatic", "backupDaily", "backupNow", "backupFinishRestore" -> backupBackground(result) {
                    when(call.method) {
                        "backupStatus" -> backups.status()
                        "backupAutomatic" -> backups.automatic(call.argument<Boolean>("enabled")==true)
                        "backupDaily" -> backups.daily()
                        "backupNow" -> backups.create(call.argument<String>("kind")?:"manual",call.argument<String>("json"))
                        else -> {backups.finishRestore(call.argument<String>("token")?:"",call.argument<Boolean>("keep")==true);null}
                    }
                }
                "backupFolder", "backupRestoreFile" -> {
                    if(backupPicker!=null){result.error("backup_busy","A backup file picker is already open.",null)}else{
                        backupPicker=result
                        try {
                            if(call.method=="backupFolder")startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION),42)
                            else startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply{type="*/*";addCategory(Intent.CATEGORY_OPENABLE);addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)},43)
                        }catch(_:Exception){backupPicker=null;result.error("backup_unavailable","The Android file picker is unavailable on this firmware.",null)}
                    }
                }
                "updatesCancelDownload" -> { updates.cancelDownload();result.success(null) }
                "updatesStatus", "updatesSave", "updatesCheck", "updatesAutoCheck", "updatesDownload", "updatesInstall" -> updateWorker.execute {
                    try {
                        val value:Any?=when(call.method) {
                            "updatesStatus" -> updates.status()
                            "updatesSave" -> updates.save(call.argument<String>("repository")?:"",call.argument<Boolean>("automatic")?:false)
                            "updatesCheck" -> updates.check()
                            "updatesAutoCheck" -> updates.check(automatic=true)
                            "updatesDownload" -> updates.download()
                            else -> updates.installerIntent()
                        }
                        runOnUiThread {
                            if (isDestroyed || isFinishing) { result.error("update_closed","Update page closed; reopen it to continue.",null);return@runOnUiThread }
                            try { if(value is Intent){startActivity(value);result.success(null)}else result.success(value) }
                            catch(_:Exception){result.error("update_unavailable","Android could not open the package installer. Existing app data is kept.",null)}
                        }
                    } catch(t:Exception) {
                        val message=if(t is IllegalArgumentException || t is IllegalStateException)t.message?:"Update operation failed." else "Update unavailable. Check the network and release APK; your installed app and data are kept."
                        runOnUiThread { result.error("update_failed",message,null) }
                    }
                }
                "updatesPermission" -> {try{startActivity(updates.permissionIntent());result.success(null)}catch(_:Exception){result.error("update_unavailable","This firmware does not expose install permissions. Use the checked Mac/ADB updater.",null)}}
                "aiSecureInput" -> { if(call.argument<Boolean>("enabled")==true)window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE);result.success(null) }
                "aiStatus", "aiSave", "aiClear", "aiExtract", "aiExtractImage" -> aiWorker.execute {
                    try {
                        val value:Any?=when(call.method) {
                            "aiStatus" -> ai.status()
                            "aiSave" -> { ai.save(call.argument<String>("secret")?:"", call.argument<String>("model")?:"", call.argument<Boolean>("enabled")?:false);ai.status() }
                            "aiClear" -> { ai.clear();ai.status() }
                            "aiExtractImage" -> ai.extractImage(call.argument<ByteArray>("png")?:byteArrayOf(),call.argument<String>("localDate")?:"",call.argument<Int>("offsetMinutes")?:0,call.argument<Int>("localTimeMinutes")?:-1)
                            else -> ai.extract(call.argument<List<String>>("texts")?:emptyList(),call.argument<String>("localDate")?:"",call.argument<Int>("offsetMinutes")?:0,call.argument<Int>("localTimeMinutes")?:-1)
                        }
                        runOnUiThread { result.success(value) }
                    } catch(t:OpenRouterHttpException) {
                        runOnUiThread { result.error("ai_http", "OpenRouter HTTP request failed.", t.diagnostics) }
                    } catch(t:Exception) {
                        val message=if(t is IllegalArgumentException || t is IllegalStateException) t.message?:"AI operation failed." else "OpenRouter or secure key storage unavailable. No plaintext fallback. Your ink and drafts are kept."
                        runOnUiThread { result.error("ai_unavailable",message,null) }
                    }
                }
                "load" -> background(result) { synchronized(BoardFileAccess.lock){if(store.baseFile.exists()||File(store.baseFile.path+".bak").exists()) String(store.readFully(),Charsets.UTF_8) else null} }
                "save" -> background(result) {
                    synchronized(BoardFileAccess.lock){
                    val json=call.argument<String>("json")?:error("Missing board")
                    require(json.length<=8_000_000){"Board is too large"}
                    val next=JSONObject(json)
                    val current=if(store.baseFile.exists())JSONObject(String(store.readFully(),Charsets.UTF_8)).getInt("revision") else 0
                    require(current==call.argument<Int>("expectedRevision")){"Board changed. Restart before saving."}
                    require(next.getInt("revision")==current+1){"Invalid revision"}
                    val output=store.startWrite()
                    try { output.write(json.toByteArray(Charsets.UTF_8));store.finishWrite(output) }catch(t:Throwable){store.failWrite(output);throw t}
                    null
                    }
                }
                "recognize" -> recognize(call.argument<List<Map<String,Any>>>("strokes")?:emptyList(),result)
                "photos" -> {
                    if(photoResult!=null){result.error("busy","Photo picker already open",null)}else{
                        photoResult=result
                        try {startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply{type="image/*";addCategory(Intent.CATEGORY_OPENABLE);putExtra(Intent.EXTRA_ALLOW_MULTIPLE,true)},41)}catch(_:Exception){photoResult=null;result.error("unavailable","No photo picker is available on this device.",null)}
                    }
                }
                "openMedia" -> {
                    try {
                        startActivity(MediaShortcuts.intent(call.argument<String>("service") ?: ""))
                        result.success(null)
                    } catch (_: IllegalArgumentException) {
                        result.error("media_invalid", "Choose YouTube or YouTube TV.", null)
                    } catch (_: ActivityNotFoundException) {
                        result.error("media_unavailable", "Firefox is not installed or enabled. Install or enable Firefox, then try again.", null)
                    } catch (_: SecurityException) {
                        result.error("media_unavailable", "Android blocked Firefox. Check device restrictions.", null)
                    } catch (_: Exception) {
                        result.error("media_unavailable", "Firefox could not open this shortcut. Your board is unchanged.", null)
                    }
                }
                "settings" -> {try{startActivity(Intent(when(call.argument<String>("page")){"home"->Settings.ACTION_HOME_SETTINGS;"developer"->Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS;else->Settings.ACTION_SETTINGS}));result.success(null)}catch(_:Exception){result.error("unavailable","This settings screen is unavailable on this firmware.",null)}}
                else -> result.notImplemented()
            }
        }
    }
    override fun onDestroy(){updateWorker.shutdownNow();aiWorker.shutdownNow();worker.shutdown();super.onDestroy()}
    private fun background(result:MethodChannel.Result, action:()->Any?){worker.execute{try{val value=action();runOnUiThread{result.success(value)}}catch(_:Exception){runOnUiThread{result.error("operation_failed","The local operation failed. Existing board data has been preserved.",null)}}}}
    private fun backupBackground(result:MethodChannel.Result, action:()->Any?){worker.execute{try{val value=action();runOnUiThread{result.success(value)}}catch(t:Exception){val message=if(t is IllegalArgumentException||t is IllegalStateException)t.message?:"Backup operation failed. Current data is kept." else "Backup unavailable. Check the local folder or USB drive. Current data is kept.";runOnUiThread{result.error("backup_failed",message,null)}}}}
    private fun recognize(lines:List<Map<String,Any>>,result:MethodChannel.Result) {
        if(lines.isEmpty()){result.error("empty","Select some handwriting first.",null);return}
        val id=DigitalInkRecognitionModelIdentifier.fromLanguageTag("en-US")!!
        val model=DigitalInkRecognitionModel.builder(id).build()
        val manager=RemoteModelManager.getInstance()
        fun runRecognition(){
            try{
                val ink=Ink.builder();var count=0
                lines.forEach { line ->
                    val stroke=Ink.Stroke.builder()
                    @Suppress("UNCHECKED_CAST") val points=line["points"] as List<Map<String,Any>>
                    points.forEach {p->if(++count>100000)error("Too much ink");stroke.addPoint(Ink.Point.create((p["x"] as Number).toFloat(),(p["y"] as Number).toFloat(),(p["t"] as Number).toLong()))}
                    if(points.isNotEmpty())ink.addStroke(stroke.build())
                }
                val recognizer=DigitalInkRecognition.getClient(DigitalInkRecognizerOptions.builder(model).build())
                recognizer.recognize(ink.build()).addOnSuccessListener{r->recognizer.close();result.success(r.candidates.map{it.text}.filter{it.isNotBlank()}.distinct().take(5))}.addOnFailureListener{recognizer.close();result.error("recognition","Could not read this handwriting. Your ink is kept.",null)}
            }catch(_:Exception){result.error("invalid_ink","Could not process these strokes. Your ink is kept.",null)}
        }
        manager.isModelDownloaded(model).addOnSuccessListener{available->if(available)runRecognition()else manager.download(model,DownloadConditions.Builder().build()).addOnSuccessListener{runRecognition()}.addOnFailureListener{result.error("model","English model could not download. Check the connection. Your ink is kept.",null)}}.addOnFailureListener{result.error("model","English handwriting model is unavailable.",null)}
    }
    @Deprecated("Platform callback used for Android 10 document picker")
    override fun onActivityResult(request:Int,code:Int,data:Intent?){
        super.onActivityResult(request,code,data)
        if(request==42||request==43){
            val result=backupPicker?:return;backupPicker=null
            val uri=data?.data
            if(code!=Activity.RESULT_OK||uri==null){result.success(null);return}
            backupBackground(result){if(request==42)backups.chooseFolder(uri,data.flags)else backups.prepareRestore(uri)}
            return
        }
        if(request!=41)return
        val result=photoResult?:return;photoResult=null
        if(code!=Activity.RESULT_OK){result.success(emptyList<String>());return}
        val uris=if(data?.clipData!=null)(0 until data.clipData!!.itemCount).map{data.clipData!!.getItemAt(it).uri}else listOfNotNull(data?.data)
        background(result){
            require(uris.size<=30){"Select at most 30 photos"}
            val directory=File(filesDir,"photos").apply{mkdirs()}
            val created=mutableListOf<File>()
            try{uris.map {uri->
                val file=File(directory,UUID.randomUUID().toString()+".img");created.add(file)
                contentResolver.openInputStream(uri).use{input->requireNotNull(input);file.outputStream().use{out->val buf=ByteArray(65536);var total=0;while(true){val n=input.read(buf);if(n<0)break;total+=n;require(total<=30*1024*1024){"Photo too large"};out.write(buf,0,n)}}}
                val options=BitmapFactory.Options().apply{inJustDecodeBounds=true};BitmapFactory.decodeFile(file.path,options);require(options.outWidth>0&&options.outHeight>0){"Unsupported photo"};file.path
            }}catch(t:Exception){created.forEach{it.delete()};throw t}
        }
    }
}
