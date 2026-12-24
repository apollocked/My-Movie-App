package com.apollo.my_movies

import android.app.Dialog
import android.graphics.PixelFormat
import android.graphics.drawable.Animatable
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.view.View
import android.view.WindowManager
import android.widget.ImageView
import io.flutter.embedding.android.FlutterActivity
import java.util.concurrent.FutureTask

class MainActivity : FlutterActivity() {
    // Animated splash for Android 11 and older. From Android 12 the system plays it (values-v31).
    // It has a window and a thread of its own, because Flutter keeps this activity's window
    // blank and the main thread busy until its first frame.
    private var splashHandler: Handler? = null
    private var splash: Dialog? = null // only touched on the splash thread

    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { view ->
                // The animated logo is a surface of its own, so it does not fade with its parent.
                view.iconView?.let { fadeOut(it) {} }
                fadeOut(view) { view.remove() }
            }
        } else {
            val thread = HandlerThread("splash").apply { start() }
            splashHandler = Handler(thread.looper).apply { post(::showSplash) }
        }
        super.onCreate(savedInstanceState)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        splashHandler?.post { splash?.window?.decorView?.let { fadeOut(it, ::closeSplash) } }
    }

    override fun onDestroy() {
        // Wait for it: Android crashes if a window of another thread is still open after this.
        val close = FutureTask(::closeSplash, Unit)
        if (splashHandler?.post(close) == true) close.get()
        super.onDestroy()
    }

    private fun showSplash() {
        val logo = ImageView(this).apply {
            scaleType = ImageView.ScaleType.CENTER
            setImageResource(R.drawable.splash_crystal)
        }
        splash = Dialog(this, R.style.LaunchTheme).apply {
            window?.run {
                setFormat(PixelFormat.TRANSLUCENT) // lets the app show through while fading out
                setWindowAnimations(0)
                addFlags(
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
                )
            }
            setContentView(logo)
            show()
        }
        (logo.drawable as Animatable).start()
    }

    private fun closeSplash() {
        splash?.dismiss()
        splash = null
        splashHandler?.looper?.quitSafely()
    }

    // 200 ms, the same as Flutter's splash fade on iPhone.
    private fun fadeOut(view: View, end: () -> Unit) {
        view.animate().alpha(0f).setDuration(200).withEndAction(end)
    }
}
