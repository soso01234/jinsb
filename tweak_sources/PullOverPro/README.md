# PullOver Pro for jinsb

Pull any app over the one in use, from a handle at the edge of the screen — the
[c1d3r](https://github.com/c1d3rdev/PullOver-Pro) tweak (GPL-3.0), as updated for
iOS 15–27 by [Jond_ie](https://github.com/Jond-ie/pulloverpro), ported to jinsb.

Long-press the handle for QuickSwitch: recent apps, tap one to pull it over, or drag it to the
middle to open it full screen. Settings apply without a respring.

## Build

On macOS, with Theos and Xcode:

```sh
tools/add_tweak.sh tweak_sources/PullOverPro PullOverPro   # -> jinsb/Tweaks/PullOverPro/*.s
TEAM=<team id> BID=<bundle id> ./build.sh
```

Then switch PullOver Pro on in the app's Tweaks tab. The settings are the `PullOverPro` entry
in `jinsb/Prefs.m`, read through `rl_pref`.

## What changed for jinsb

- **Settings**: no preference bundle and no Darwin notification. `POApplicationHelper`
  reads `rl_pref("PullOverPro", …)` on every call; `Tweak.xm` rebuilds the drawer from
  `rl_pref_changed`. `hideHandle` and the Triggr add-on are gone (no jailbreak).
- **QuickSwitch style**: only "Recent Apps" is populated. The "Favorites" picker used AltList,
  which has no jinsb equivalent, so `favorites` is always empty in this port.
- **External commands**: the Darwin notifications `…/open`, `…/close`, `…/toggle` are not
  observed — jinsb has no Darwin-notify bridge into SpringBoard.
- **Handle icon**: the jailbreak layout's `rocket.png` is not bundled, so the drag hint uses a
  system template image.
- **State** (handle position, last pinned app, nub) uses an `NSUserDefaults` suite as before;
  it is best effort and may reset to defaults.

Everything else — the drawer, scene hosting (`ContextHostManager`), lock-state visibility,
close-on-home, landscape hiding — is the iOS 15–27 code as-is.

## Status

Source port only. It has **not** been compiled or run on a device in this tree: `add_tweak.sh`
needs macOS, Theos and Xcode, and jinsb itself targets iOS 27.0–27.2.1 (arm64e).
