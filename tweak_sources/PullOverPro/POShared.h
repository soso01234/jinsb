// jinsb port: shared constants, without the jailbreak parts of the rootless version.
//
// The original (c1d3r, GPL-3.0) and the iOS 15-27 rootless port (Jond_ie) kept settings in a
// CFPreferences domain and watched a Darwin notification for changes. In jinsb there is no
// preference bundle and no Darwin notification: settings are edited in the app's "Tweaks" tab
// and read through rl_pref("PullOverPro", key) (see POApplicationHelper.m and the "PullOverPro"
// entry in jinsb/Prefs.m). PODomain / POStateDomain are kept only as names for the state store.
#define PODomain @"com.jinsb.pulloverpro"
#define POStateDomain @"com.jinsb.pulloverpro.state"   // handle position, last pinned app (best effort)
#define POPrefsChangedNotification "com.jinsb.pulloverpro/changed"

// Commands other tweaks can post (Darwin notifications). jinsb has no Darwin-notify bridge, so
// these names are kept for documentation only; nothing in this port observes them.
#define POOpenNotification "com.jinsb.pulloverpro/open"
#define POCloseNotification "com.jinsb.pulloverpro/close"
#define POToggleNotification "com.jinsb.pulloverpro/toggle"

// "Hide Handle" only existed with the PullOver Pro for Triggr add-on, which needs a jailbreak.
// There is no such add-on in jinsb, so the handle can never be hidden this way.
static inline BOOL POTriggrAddonInstalled(void) {
    return NO;
}
