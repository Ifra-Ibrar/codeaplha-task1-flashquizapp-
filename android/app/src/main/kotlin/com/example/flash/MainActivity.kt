package com.example.flash

import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.view.animation.AlphaAnimation
import android.widget.FrameLayout
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)  // ✅ Must be called first!

        // Create a temporary splash overlay
        val splashView = FrameLayout(this)
        splashView.setBackgroundResource(R.drawable.launch_background)
        addContentView(
            splashView,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        )

        // Apply fade-out animation to splash overlay
        val fadeOut = AlphaAnimation(1f, 0f)
        fadeOut.duration = 600
        fadeOut.fillAfter = true

        // Wait a short time before fading out
        Handler(Looper.getMainLooper()).postDelayed({
            splashView.startAnimation(fadeOut)
            Handler(Looper.getMainLooper()).postDelayed({
                splashView.visibility = View.GONE
            }, 600)
        }, 300)
    }
}
