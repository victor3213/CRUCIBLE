package com.crucible.forge;

import android.app.Activity;
import android.util.Log;

import androidx.annotation.NonNull;

import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.HashSet;
import java.util.Set;

public class CrucibleAdMobPlugin extends GodotPlugin {
    private static final String TAG = "CrucibleAdMob";
    private RewardedAd rewardedAd = null;
    private boolean initializing = false;
    private boolean sdkReady = false;
    private String pendingLoadUnitId = null;

    public CrucibleAdMobPlugin(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "CrucibleAdMob";
    }

    @NonNull
    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();
        signals.add(new SignalInfo("on_rewarded_ad_loaded"));
        signals.add(new SignalInfo("on_rewarded_ad_failed_to_load", String.class));
        signals.add(new SignalInfo("on_user_earned_reward", String.class, Integer.class));
        signals.add(new SignalInfo("on_rewarded_ad_closed"));
        return signals;
    }

    @UsedByGodot
    public void initialize() {
        Activity activity = getActivity();
        if (activity == null || sdkReady || initializing) {
            return;
        }
        initializing = true;
        Log.i(TAG, "Starting Google Mobile Ads SDK initialization...");
        activity.runOnUiThread(() -> {
            MobileAds.initialize(activity, initializationStatus -> {
                sdkReady = true;
                initializing = false;
                Log.i(TAG, "Google Mobile Ads SDK initialized!");
                if (pendingLoadUnitId != null) {
                    String unitId = pendingLoadUnitId;
                    pendingLoadUnitId = null;
                    load_rewarded_ad(unitId);
                }
            });
        });
    }

    @UsedByGodot
    public void load_rewarded_ad(final String adUnitId) {
        Activity activity = getActivity();
        if (activity == null) {
            emitSignal("on_rewarded_ad_failed_to_load", "Activity null");
            return;
        }
        if (!sdkReady) {
            pendingLoadUnitId = adUnitId;
            if (!initializing) {
                initialize();
            }
            Log.i(TAG, "SDK not ready yet — queued load for " + adUnitId);
            return;
        }
        Log.i(TAG, "Loading RewardedAd: " + adUnitId);
        activity.runOnUiThread(() -> {
            AdRequest adRequest = new AdRequest.Builder().build();
            RewardedAd.load(activity, adUnitId, adRequest, new RewardedAdLoadCallback() {
                @Override
                public void onAdLoaded(@NonNull RewardedAd ad) {
                    rewardedAd = ad;
                    Log.i(TAG, "RewardedAd LOADED successfully!");
                    emitSignal("on_rewarded_ad_loaded");
                }

                @Override
                public void onAdFailedToLoad(@NonNull LoadAdError loadAdError) {
                    rewardedAd = null;
                    String msg = "Code " + loadAdError.getCode() + ": " + loadAdError.getMessage();
                    Log.w(TAG, "RewardedAd FAILED to load: " + msg);
                    emitSignal("on_rewarded_ad_failed_to_load", msg);
                }
            });
        });
    }

    @UsedByGodot
    public void show_rewarded_ad() {
        Activity activity = getActivity();
        if (activity == null) {
            emitSignal("on_rewarded_ad_closed");
            return;
        }
        activity.runOnUiThread(() -> {
            if (rewardedAd == null) {
                Log.w(TAG, "show_rewarded_ad called but rewardedAd is null");
                emitSignal("on_rewarded_ad_closed");
                return;
            }
            RewardedAd adToShow = rewardedAd;
            rewardedAd = null;

            adToShow.setFullScreenContentCallback(new FullScreenContentCallback() {
                @Override
                public void onAdDismissedFullScreenContent() {
                    Log.i(TAG, "RewardedAd dismissed");
                    emitSignal("on_rewarded_ad_closed");
                }

                @Override
                public void onAdFailedToShowFullScreenContent(@NonNull AdError adError) {
                    Log.w(TAG, "RewardedAd failed to show: " + adError.getMessage());
                    emitSignal("on_rewarded_ad_closed");
                }
            });

            Log.i(TAG, "Showing RewardedAd now...");
            adToShow.show(activity, rewardItem -> {
                Log.i(TAG, "User earned reward: " + rewardItem.getType() + " x" + rewardItem.getAmount());
                emitSignal("on_user_earned_reward", rewardItem.getType(), rewardItem.getAmount());
            });
        });
    }
}
