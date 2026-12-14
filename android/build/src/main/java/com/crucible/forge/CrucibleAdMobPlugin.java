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
    private boolean initialized = false;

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
        if (activity == null || initialized) {
            return;
        }
        initialized = true;
        activity.runOnUiThread(() -> {
            MobileAds.initialize(activity, initializationStatus ->
                Log.i(TAG, "Google Mobile Ads SDK initialized")
            );
        });
    }

    @UsedByGodot
    public void load_rewarded_ad(final String adUnitId) {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        activity.runOnUiThread(() -> {
            AdRequest adRequest = new AdRequest.Builder().build();
            RewardedAd.load(activity, adUnitId, adRequest, new RewardedAdLoadCallback() {
                @Override
                public void onAdLoaded(@NonNull RewardedAd ad) {
                    rewardedAd = ad;
                    Log.i(TAG, "Rewarded ad loaded");
                    emitSignal("on_rewarded_ad_loaded");
                }

                @Override
                public void onAdFailedToLoad(@NonNull LoadAdError loadAdError) {
                    rewardedAd = null;
                    Log.w(TAG, "Rewarded ad failed to load: " + loadAdError.getMessage());
                    emitSignal("on_rewarded_ad_failed_to_load", loadAdError.getMessage());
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
                emitSignal("on_rewarded_ad_closed");
                return;
            }
            RewardedAd adToShow = rewardedAd;
            rewardedAd = null;

            adToShow.setFullScreenContentCallback(new FullScreenContentCallback() {
                @Override
                public void onAdDismissedFullScreenContent() {
                    Log.i(TAG, "Rewarded ad dismissed");
                    emitSignal("on_rewarded_ad_closed");
                }

                @Override
                public void onAdFailedToShowFullScreenContent(@NonNull AdError adError) {
                    Log.w(TAG, "Rewarded ad failed to show: " + adError.getMessage());
                    emitSignal("on_rewarded_ad_closed");
                }
            });

            adToShow.show(activity, rewardItem -> {
                Log.i(TAG, "User earned reward: " + rewardItem.getType() + " x" + rewardItem.getAmount());
                emitSignal("on_user_earned_reward", rewardItem.getType(), rewardItem.getAmount());
            });
        });
    }
}
