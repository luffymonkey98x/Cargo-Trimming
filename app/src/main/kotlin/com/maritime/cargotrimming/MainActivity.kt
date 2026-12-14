package com.maritime.cargotrimming

import android.annotation.SuppressLint
import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.webkit.JavascriptInterface
import android.webkit.ValueCallback
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.Toast
import android.window.OnBackInvokedCallback
import android.window.OnBackInvokedDispatcher
import java.io.IOException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class MainActivity : Activity() {

    private lateinit var rootView: FrameLayout
    private lateinit var webView: WebView
    private var filePathCallback: ValueCallback<Array<Uri>>? = null
    private var pendingPdfJson: String? = null
    private var pendingJsonExport: String? = null
    private var backInvokedCallback: OnBackInvokedCallback? = null
    private val ioExecutor: ExecutorService = Executors.newSingleThreadExecutor()

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        pendingPdfJson = savedInstanceState?.getString(STATE_PENDING_PDF_JSON)
        pendingJsonExport = savedInstanceState?.getString(STATE_PENDING_JSON_EXPORT)

        rootView = FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#EEF3F8"))
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        }
        val root = rootView

        webView = WebView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            setBackgroundColor(Color.parseColor("#EEF3F8"))
            overScrollMode = View.OVER_SCROLL_NEVER

            settings.apply {
                javaScriptEnabled = true
                domStorageEnabled = true
                allowFileAccess = false
                allowContentAccess = true
                @Suppress("DEPRECATION")
                allowFileAccessFromFileURLs = false
                @Suppress("DEPRECATION")
                allowUniversalAccessFromFileURLs = false
                builtInZoomControls = false
                displayZoomControls = false
                setSupportZoom(false)
                cacheMode = WebSettings.LOAD_NO_CACHE
            }

            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                    val url = request?.url?.toString()
                    return url == null || !url.startsWith("file:///android_asset/")
                }
            }

            webChromeClient = object : WebChromeClient() {
                override fun onShowFileChooser(
                    webView: WebView?,
                    callback: ValueCallback<Array<Uri>>?,
                    fileChooserParams: FileChooserParams?
                ): Boolean {
                    filePathCallback?.onReceiveValue(null)
                    filePathCallback = callback
                    return try {
                        val acceptTypes = fileChooserParams?.acceptTypes?.filterNotNull().orEmpty()
                        val isJsonPicker = acceptTypes.any { it.contains("json", ignoreCase = true) }
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                            putExtra(
                                Intent.EXTRA_MIME_TYPES,
                                if (isJsonPicker) {
                                    arrayOf(
                                        "application/json",
                                        "text/json",
                                        "text/plain",
                                        "application/octet-stream",
                                        "*/*"
                                    )
                                } else {
                                    arrayOf(
                                        "text/csv",
                                        "text/plain",
                                        "text/tab-separated-values",
                                        "text/comma-separated-values",
                                        "application/csv",
                                        "application/json",
                                        "*/*"
                                    )
                                }
                            )
                        }
                        val chooserTitle = if (isJsonPicker) "Import Vessel JSON" else "Import Hydrostatic CSV / TXT"
                        @Suppress("DEPRECATION")
                        startActivityForResult(
                            Intent.createChooser(intent, chooserTitle),
                            FILE_CHOOSER_REQUEST_CODE
                        )
                        true
                    } catch (_: Exception) {
                        filePathCallback?.onReceiveValue(null)
                        filePathCallback = null
                        false
                    }
                }
            }

            addJavascriptInterface(AndroidBridge(), "AndroidBridge")
        }

        root.addView(webView)
        setContentView(root)

        root.setOnApplyWindowInsetsListener { view, insets ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val sysBars = insets.getInsets(
                    WindowInsets.Type.systemBars() or
                        WindowInsets.Type.displayCutout() or
                        WindowInsets.Type.ime()
                )
                view.setPadding(sysBars.left, sysBars.top, sysBars.right, sysBars.bottom)
                WindowInsets.CONSUMED
            } else {
                @Suppress("DEPRECATION")
                view.setPadding(
                    insets.systemWindowInsetLeft,
                    insets.systemWindowInsetTop,
                    insets.systemWindowInsetRight,
                    insets.systemWindowInsetBottom
                )
                @Suppress("DEPRECATION")
                insets.consumeSystemWindowInsets()
            }
        }
        root.requestApplyInsets()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val cb = OnBackInvokedCallback {
                if (::webView.isInitialized && webView.canGoBack()) {
                    webView.goBack()
                } else {
                    finish()
                }
            }
            backInvokedCallback = cb
            onBackInvokedDispatcher.registerOnBackInvokedCallback(
                OnBackInvokedDispatcher.PRIORITY_DEFAULT,
                cb
            )
        }

        val restored = if (savedInstanceState != null) webView.restoreState(savedInstanceState) else null
        if (restored == null) {
            webView.loadUrl("file:///android_asset/index.html")
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == FILE_CHOOSER_REQUEST_CODE) {
            val result = if (resultCode == RESULT_OK && data?.data != null) {
                arrayOf(data.data!!)
            } else {
                null
            }
            filePathCallback?.onReceiveValue(result)
            filePathCallback = null
        } else if (requestCode == PDF_EXPORT_REQUEST_CODE) {
            val pdfJson = pendingPdfJson
            pendingPdfJson = null
            val uri = data?.data
            if (resultCode == RESULT_OK && uri != null && pdfJson != null) {
                ioExecutor.execute {
                    try {
                        val report = SurveyPdf.fromJson(pdfJson)
                        val out = contentResolver.openOutputStream(uri)
                            ?: throw IOException("Unable to open output stream")
                        out.use { SurveyPdf.write(report, it) }
                        runOnUiThread {
                            if (!isDestroyed) {
                                Toast.makeText(this, "PDF report saved", Toast.LENGTH_SHORT).show()
                            }
                        }
                    } catch (e: Exception) {
                        runOnUiThread {
                            if (!isDestroyed) {
                                Toast.makeText(this, "PDF export failed: ${e.message}", Toast.LENGTH_LONG).show()
                            }
                        }
                    }
                }
            }
        } else if (requestCode == JSON_EXPORT_REQUEST_CODE) {
            val jsonContent = pendingJsonExport
            pendingJsonExport = null
            val uri = data?.data
            if (resultCode == RESULT_OK && uri != null && jsonContent != null) {
                ioExecutor.execute {
                    try {
                        val out = contentResolver.openOutputStream(uri)
                            ?: throw IOException("Unable to open output stream")
                        out.use {
                            it.write(jsonContent.toByteArray(Charsets.UTF_8))
                            it.flush()
                        }
                        runOnUiThread {
                            if (!isDestroyed) {
                                Toast.makeText(this, "Vessel JSON saved", Toast.LENGTH_SHORT).show()
                            }
                        }
                    } catch (e: Exception) {
                        runOnUiThread {
                            if (!isDestroyed) {
                                Toast.makeText(this, "JSON export failed: ${e.message}", Toast.LENGTH_LONG).show()
                            }
                        }
                    }
                }
            }
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        if (::webView.isInitialized) {
            webView.saveState(outState)
        }
        pendingPdfJson?.let { outState.putString(STATE_PENDING_PDF_JSON, it) }
        pendingJsonExport?.let { outState.putString(STATE_PENDING_JSON_EXPORT, it) }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        if (::webView.isInitialized && webView.canGoBack()) {
            webView.goBack()
        } else {
            @Suppress("DEPRECATION")
            super.onBackPressed()
        }
    }

    override fun onDestroy() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            backInvokedCallback?.let {
                onBackInvokedDispatcher.unregisterOnBackInvokedCallback(it)
            }
            backInvokedCallback = null
        }
        ioExecutor.shutdown()
        filePathCallback?.onReceiveValue(null)
        filePathCallback = null
        pendingPdfJson = null
        pendingJsonExport = null
        if (::webView.isInitialized) {
            webView.destroy()
        }
        super.onDestroy()
    }

    private inner class AndroidBridge {
        @JavascriptInterface
        fun copyText(text: String) {
            runOnUiThread {
                val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
                clipboard?.setPrimaryClip(ClipData.newPlainText("Draft Survey & Trimming Report", text))
            }
        }

        @JavascriptInterface
        fun setSystemTheme(isDark: Boolean) {
            runOnUiThread {
                val bg = Color.parseColor(if (isDark) "#0B121B" else "#EEF3F8")
                if (::rootView.isInitialized) rootView.setBackgroundColor(bg)
                if (::webView.isInitialized) webView.setBackgroundColor(bg)
                @Suppress("DEPRECATION")
                window.statusBarColor = bg
                @Suppress("DEPRECATION")
                window.navigationBarColor = bg
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    val appearance = if (isDark) 0 else (
                        WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or
                        WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS
                    )
                    window.insetsController?.setSystemBarsAppearance(
                        appearance,
                        WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or
                        WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS
                    )
                } else {
                    @Suppress("DEPRECATION")
                    var flags = if (isDark) 0 else View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR
                    if (!isDark && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                        @Suppress("DEPRECATION")
                        flags = flags or View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR
                    }
                    @Suppress("DEPRECATION")
                    window.decorView.systemUiVisibility = flags
                }
            }
        }

        @JavascriptInterface
        fun exportSurveyPdf(reportJson: String, fileName: String) {
            runOnUiThread {
                try {
                    // Validate JSON up front before launching the system Save picker
                    SurveyPdf.fromJson(reportJson)
                    pendingPdfJson = reportJson
                    val safeName = fileName.ifBlank { "Draft-Survey-Report.pdf" }
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/pdf"
                        putExtra(Intent.EXTRA_TITLE, if (safeName.endsWith(".pdf")) safeName else "$safeName.pdf")
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, PDF_EXPORT_REQUEST_CODE)
                } catch (e: Exception) {
                    pendingPdfJson = null
                    Toast.makeText(this@MainActivity, "Cannot export PDF: ${e.message}", Toast.LENGTH_LONG).show()
                }
            }
        }

        @JavascriptInterface
        fun exportJsonFile(jsonContent: String, fileName: String) {
            runOnUiThread {
                try {
                    pendingJsonExport = jsonContent
                    val safeName = fileName.ifBlank { "vessel-profile.json" }
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/json"
                        putExtra(Intent.EXTRA_TITLE, if (safeName.endsWith(".json", ignoreCase = true)) safeName else "$safeName.json")
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, JSON_EXPORT_REQUEST_CODE)
                } catch (e: Exception) {
                    pendingJsonExport = null
                    Toast.makeText(this@MainActivity, "Cannot export JSON: ${e.message}", Toast.LENGTH_LONG).show()
                }
            }
        }
    }

    companion object {
        private const val FILE_CHOOSER_REQUEST_CODE = 1001
        private const val PDF_EXPORT_REQUEST_CODE = 1002
        private const val JSON_EXPORT_REQUEST_CODE = 1003
        private const val STATE_PENDING_PDF_JSON = "pending_pdf_json"
        private const val STATE_PENDING_JSON_EXPORT = "pending_json_export"
    }
}
