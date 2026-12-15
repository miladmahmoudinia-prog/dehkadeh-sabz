package ir.dehkadehsabz.gilehja;

import android.app.Activity;
import android.graphics.Bitmap;
import android.os.Handler;
import android.os.Looper;
import android.view.PixelCopy;
import android.widget.FrameLayout;
import android.widget.ImageView;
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
    private ImageView snapshot;
    private long revision;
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
        FrameLayout layout = new FrameLayout(this);
        layout.addView(game);
        snapshot = new ImageView(this);
        snapshot.setScaleType(ImageView.ScaleType.FIT_XY);
        snapshot.setVisibility(View.GONE);
        layout.addView(snapshot, new FrameLayout.LayoutParams(-1, -1));
        setContentView(layout);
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

    // Retain the last composited frame in RAM while the WebView surface is recreated.
    @Override protected void onPause() {
        paused = true;
        final long id = ++revision;
        int w = game.getWidth(), h = game.getHeight();
        if (w > 0 && h > 0 && !isFinishing() && snapshot.getVisibility() != View.VISIBLE) {
            float scale = Math.min(1f, 1280f / Math.max(w, h));
            try {
                Bitmap frame = Bitmap.createBitmap(Math.round(w * scale), Math.round(h * scale),
                        Bitmap.Config.ARGB_8888);
                PixelCopy.request(getWindow(), frame, result -> {
                    if (result == PixelCopy.SUCCESS && id == revision && paused && !isDestroyed()) {
                        snapshot.setImageBitmap(frame);
                        snapshot.setVisibility(View.VISIBLE);
                    }
                }, new Handler(Looper.getMainLooper()));
            } catch (IllegalArgumentException | IllegalStateException ignored) {
                // Some devices already detached the window during task switching.
            }
        }
        game.onPause();
        super.onPause();
    }

    private void reveal(long id) {
        if (id != revision || paused || isDestroyed()) return;
        snapshot.setVisibility(View.GONE);
        snapshot.setImageDrawable(null);
    }

    @Override protected void onResume() {
        super.onResume();
        game.onResume();
        if (!paused) return;
        paused = false;
        final long id = ++revision;
        game.postDelayed(() -> reveal(id), 1800);
        game.evaluateJavascript("window.resumeVillage && window.resumeVillage()", result -> {
            if (id != revision || paused || isDestroyed()) return;
            game.postVisualStateCallback(id, new WebView.VisualStateCallback() {
                @Override public void onComplete(long requestId) {
                    game.postOnAnimation(() -> game.postOnAnimation(() -> reveal(requestId)));
                }
            });
        });
    }

    @Override protected void onDestroy() {
        ++revision;
        snapshot.setImageDrawable(null);
        game.destroy();
        super.onDestroy();
    }
}
