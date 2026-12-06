package br.app.biblialivre.biblequiz

import android.annotation.SuppressLint
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient

/**
 * Bible Quiz 1.0: one screen, a WebView that opens the quiz screen
 * (assets/ui/index.html, copied from app/ui at build time). No internet.
 * Same structure as the Quiz Biblico app.
 * - JavaScript and DOM storage on (localStorage keeps the progress, the color and the mode).
 * - Bridge QuizApp.compartilhar(text) for "Recommend the app" (Android share sheet).
 * - Android Back: asks the quiz (QuizVoltar) and only leaves the app on the Home screen.
 * - http/https links (GitHub and site, in About) open in the phone browser.
 */
class MainActivity : Activity() {

    private lateinit var web: WebView

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        web = WebView(this)
        setContentView(web)

        with(web.settings) {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowContentAccess = false
            setSupportZoom(false)
        }
        web.setBackgroundColor(0xFFFAF8F5.toInt())
        web.addJavascriptInterface(Ponte(), "QuizApp")

        web.webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
                val url = request.url
                if (url.scheme == "file") return false
                abrirFora(url)
                return true
            }
        }

        if (savedInstanceState != null) {
            web.restoreState(savedInstanceState)
        } else {
            web.loadUrl("file:///android_asset/ui/index.html")
        }
    }

    inner class Ponte {
        @JavascriptInterface
        fun compartilhar(texto: String) {
            runOnUiThread {
                val envio = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_SUBJECT, "Bible Quiz - Wisdom and Knowledge")
                    putExtra(Intent.EXTRA_TEXT, texto)
                }
                try {
                    startActivity(Intent.createChooser(envio, "Recommend the app"))
                } catch (e: ActivityNotFoundException) {
                    // No app to share with: do nothing.
                }
            }
        }
    }

    private fun abrirFora(url: Uri) {
        if (url.scheme != "http" && url.scheme != "https") return
        try {
            startActivity(Intent(Intent.ACTION_VIEW, url))
        } catch (e: ActivityNotFoundException) {
            // No browser on the phone: do nothing.
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        web.saveState(outState)
    }

    @Deprecated("Simple Activity: Back is handled here to ask the quiz.")
    override fun onBackPressed() {
        web.evaluateJavascript("(window.QuizVoltar ? window.QuizVoltar() : 'sair')") { resposta ->
            if (resposta == null || resposta == "\"sair\"" || resposta == "null") finish()
        }
    }

    override fun onDestroy() {
        web.destroy()
        super.onDestroy()
    }
}
