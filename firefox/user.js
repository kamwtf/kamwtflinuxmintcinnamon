// DarkShadow Firefox tweaks (low RAM / CPU on an Intel HD 2500 PC).
// Read at every Firefox start. Graphics settings are deliberately left alone.
// Undo: close Firefox, rename this file to user.js.bak, and copy prefs.js back from
// ~/.config/darkshadow-cinnamon-backup/firefox-<date>/

// --- memory
user_pref("dom.ipc.processCount", 4);                  // content processes (default 8); site isolation stays on
user_pref("browser.tabs.unloadOnLowMemory", true);     // unload background tabs when RAM runs low

// --- video: no AV1 hardware decode on this GPU, so YouTube falls back to cheaper VP9
user_pref("media.av1.enabled", false);

// --- AI features (local models cost RAM/CPU)
user_pref("browser.ml.enable", false);
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.ml.chat.sidebar", false);
user_pref("browser.ml.linkPreview.enabled", false);
user_pref("extensions.ml.enabled", false);

// --- telemetry and studies
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("toolkit.telemetry.archive.enabled", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.normandy.enabled", false);
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);

// --- new tab: no sponsored items
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);

// --- disk (hard drive): fewer session writes, smaller cache
user_pref("browser.sessionstore.interval", 60000);     // save open tabs every 60 s (default 15 s)
user_pref("browser.cache.disk.smart_size.enabled", false);
user_pref("browser.cache.disk.capacity", 524288);      // 512 MB, in KB

// --- look: load chrome/userChrome.css + userContent.css (the rice theme), compact layout
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.compactmode.show", true);
user_pref("browser.uidensity", 1);                     // compact
user_pref("browser.tabs.inTitlebar", 1);               // tabs in the title bar, no extra strip

// --- more RAM savings
user_pref("browser.low_commit_space_threshold_percent", 15);  // start unloading tabs when <15% RAM is free
user_pref("browser.tabs.min_inactive_duration_before_unload", 300000); // only tabs idle 5+ min
user_pref("browser.sessionhistory.max_total_viewers", 2);     // keep fewer pages cached for Back/Forward
user_pref("browser.newtabpage.activity-stream.feeds.section.highlights", false);
user_pref("browser.newtabpage.activity-stream.feeds.weatherfeed", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
