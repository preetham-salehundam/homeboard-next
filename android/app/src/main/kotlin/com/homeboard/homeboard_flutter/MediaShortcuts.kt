package com.homeboard.homeboard_flutter

import android.content.Intent
import android.net.Uri

/** Fixed public web links, explicitly opened in the browser chosen for this display. */
internal object MediaShortcuts {
    fun intent(service: String): Intent {
        val url = when (service) {
            "youtube" -> "https://www.youtube.com/"
            "youtube_tv" -> "https://tv.youtube.com/"
            else -> throw IllegalArgumentException("Choose YouTube or YouTube TV.")
        }
        return Intent(Intent.ACTION_VIEW, Uri.parse(url))
            .addCategory(Intent.CATEGORY_BROWSABLE)
            .setPackage("org.mozilla.firefox")
    }
}
