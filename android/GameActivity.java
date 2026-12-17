package ir.dehkadehsabz.gilehja;

import android.app.Activity;
import android.graphics.Rect;
import android.widget.FrameLayout;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.ByteArrayInputStream;
import java.io.IOException;

// A stable local origin keeps existing village saves accessible offline.
public final class GameActivity extends Activity {
    private static final String ORIGIN = "https://appassets.androidplatform.net/";
    private String api = "";
    private WebView game;
    private boolean paused;

    @Override public void onCreate(Bundle saved) {
        super.onCreate(saved);
        try (java.io.InputStream in = getAssets().open("cloud-config.js");
             java.util.Scanner cfg = new java.util.Scanner(in, "UTF-8")) {
            String url = cfg.findWithinHorizon("https://[a-z0-9]+[.]supabase[.]co", 0);
            if (url != null) api = url;
        } catch (IOException ignored) { /* guest only */ }
        game = new WebView(this);
        game.setBackgroundColor(0xff132336);
        WebSettings settings = game.getSettings();
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        settings.setDomStorageEnabled(true);
        settings.setJavaScriptEnabled(true);
        game.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return !request.getUrl().toString().equals(ORIGIN + "index.html");
            }

            @Override public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest request) {
                String url = request.getUrl().toString();
                if (!api.isEmpty() && !request.isForMainFrame() &&
                    (url.startsWith(api + "/auth/v1/") || url.startsWith(api + "/rest/v1/rpc/gj_"))) {
                    return null;
                }
                if (url.startsWith(ORIGIN)) {
                    String path = url.substring(ORIGIN.length());
                    String type = mediaType(path);
                    if (type != null) {
                        try {
                            return new WebResourceResponse(type, type.startsWith("text/") ? "UTF-8" : null,
                                getAssets().open(path));
                        } catch (IOException ignored) { /* serve the local error below */ }
                    }
                }
                return new WebResourceResponse("text/plain", "UTF-8", 404, "Not Found", null,
                    new ByteArrayInputStream(new byte[0]));
            }
        });
        // Immersive WebViews can ignore adjustResize. Account only for keyboard
        // overlap that the system has not already removed from the game area.
        FrameLayout root = new FrameLayout(this);
        root.addView(game);
        setContentView(root);
        Rect visible = new Rect();
        int[] location = new int[2];
        int minKeyboard = Math.round(70 * getResources().getDisplayMetrics().density);
        root.getViewTreeObserver().addOnGlobalLayoutListener(() -> {
            root.getWindowVisibleDisplayFrame(visible);
            root.getLocationOnScreen(location);
            int overlap = location[1] + root.getHeight() - visible.bottom;
            int bottom = overlap > minKeyboard && overlap < root.getHeight() ? overlap : 0;
            if (root.getPaddingBottom() != bottom) root.setPadding(0, 0, 0, bottom);
        });
        game.loadUrl(ORIGIN + "index.html");
    }

    private static String mediaType(String path) {
        switch (path) {
            case "index.html": return "text/html";
            case "style.css": return "text/css";
            case "vendor/auth.js": case "cloud-config.js": case "cloud.js": case "game.js": return "text/javascript";
            case "font.ttf": return "font/ttf";
            case "manifest.webmanifest": return "application/manifest+json";
            default: return path.matches("art/[a-z]+[.]webp") ? "image/webp" : null;
        }
    }

    @SuppressWarnings("deprecation")
    @Override public void onWindowFocusChanged(boolean focused) {
        super.onWindowFocusChanged(focused);
        if (!focused) return;
        if (Build.VERSION.SDK_INT >= 30) {
            WindowInsetsController controls = getWindow().getInsetsController();
            if (controls != null) {
                controls.hide(WindowInsets.Type.systemBars());
                controls.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            }
        } else {
            getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION |
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
        }
    }

    @Override protected void onPause() {
        paused = true;
        game.onPause();
        super.onPause();
    }

    @Override protected void onResume() {
        super.onResume();
        game.onResume();
        if (!paused) return;
        paused = false;
        // Reuse the live page without blocking input on a screenshot or a timer.
        game.postInvalidateOnAnimation();
        game.evaluateJavascript("window.resumeVillage && window.resumeVillage()", null);
    }

    @Override protected void onDestroy() {
        game.destroy();
        super.onDestroy();
    }
}
