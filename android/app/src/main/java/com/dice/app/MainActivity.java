package com.dice.app;

import android.os.Bundle;
import android.webkit.WebSettings;
import android.webkit.WebView;
import androidx.activity.EdgeToEdge;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        EdgeToEdge.enable(this);

        // 开启长按图片弹出系统菜单（保存图片/识别二维码等）
        WebView wv = getBridge().getWebView();
        if (wv != null) {
            WebSettings s = wv.getSettings();
            s.setBuiltInZoomControls(true);
            s.setDisplayZoomControls(false);
            s.setUseWideViewPort(true);
            s.setLoadWithOverviewMode(true);
            // 允许长按触发上下文菜单
            wv.setOnLongClickListener(v -> false);
            // 允许文本选择（影响长按行为）
            try {
                wv.getClass().getMethod("setOnCreateContextMenuListener",
                        android.view.View.OnCreateContextMenuListener.class);
            } catch (Exception e) { /* ignore */ }
        }
    }
}
