package br.festadagi.app;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.TextView;

public final class FestaActivity extends Activity {
    private static final Uri FESTA = Uri.parse("https://festagiovana2.vercel.app/");

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        Intent openParty = new Intent(Intent.ACTION_VIEW, FESTA);
        Bundle options = new Bundle();
        options.putBinder("android.support.customtabs.extra.SESSION", null);
        options.putInt("android.support.customtabs.extra.TOOLBAR_COLOR", 0xfff7f2e9);
        openParty.putExtras(options);
        try {
            startActivity(openParty);
            finish();
        } catch (ActivityNotFoundException unavailable) {
            TextView message = new TextView(this);
            message.setPadding(40, 40, 40, 40);
            message.setText("Ative um navegador para abrir a Festa da Gi.");
            setContentView(message);
        }
    }
}
