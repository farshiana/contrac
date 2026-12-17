package app.contraction.journal

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import package:flutter.foundation.kReleaseMode

class MainActivity : FlutterActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    // Block screenshots and the recent-apps thumbnail of the journal in release builds only,
    // so debug builds can be screenshotted (e.g. for store assets).
    if (kReleaseMode) {
      window.setFlags(
        WindowManager.LayoutParams.FLAG_SECURE,
        WindowManager.LayoutParams.FLAG_SECURE,
      )
    }
  }
}
