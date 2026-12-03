# App Store screenshots

App Store Connect marketing screenshots, versioned per release. These are not site images
(`docs/` is what Pages serves) and are uploaded to App Store Connect only, at exact slot sizes.

## Layout

```
appstore/
  manifest.json     the set: raw capture, slot, caption, position per poster
  manifest-duo.json the iPhone Duo set, composed into 1.12.0/
  raw/en, raw/da    the captures, so a set can be re-composed without re-shooting
  <version>/en, da  the composed posters to upload
  <version>/whats-new.md  the release notes, as approved (from 1.10.1)
```

Current: **`1.10.0/`**, five iPhone 6.9" posters, the same five at 6.3" (`<locale>-iphone-6.3-*`,
1206 × 2622, for the "iPhone with Dynamic Island (medium display)" slot App Store Connect puts
first on the version page), three iPad 13" posters and two Apple Watch screens (Series 11, 46 mm,
416 × 496) per locale. Apple scales the 6.9" and 13" sets down to the
smaller slots, and wants the same watch size in every locale. Superseded sets are deleted; git
history keeps them.

**`1.12.0/`** holds the iPhone Duo set for the version built with the iOS 27.1 SDK (#104), five
posters per locale. App Store Connect puts all four Duo sizes in one group, so outer and inner
screens share one set and show in the order uploaded: `duo-1` to `duo-5`. They follow the iPhone
set's order and captions, each caption once, and two of them show the inner screen unfolded in
landscape (2853 × 2007): the two-column workout (`duo-1`) and Stats with the sidebar (`duo-4`).
The other three are the outer screen (1398 × 2034).

## Order

Apple's [asset best practices](https://developer.apple.com/app-store/asset-best-practices/) ask
for screenshots in the order someone would use the app, and show up to three of them in search
results. So the set runs: a set being logged, the home screen with the pay-once promise, the
screen after a workout, Stats over the weeks, then History. The first two answer what a buyer
weighs first, how a set is logged and what the app costs; the first three are what a searcher
sees.

## Style

The style IAMJARL's apps share: dark ground, lime `#D0FF00` accent, a drawn device bezel,
captions alternating top and bottom with bleed on the top ones. Captions are concrete, with no
hype, no em-dashes, pay-once framing and no third-party names. The demo program is the library's 5×5 under the
plain name Full Body A and B for that reason.

The English set is in pounds and the Danish set in kilograms, each in its own region's date
and number format, because that is what a buyer in each storefront would see.

## Regenerating

Capture uses the app's Debug-only screenshot mode (`Shared/Services/ScreenshotMode.swift`):
demo history on an empty store, no onboarding, no permission prompts, one screen per launch.

```sh
xcrun simctl ui <device> appearance dark
xcrun simctl status_bar <device> override --time 9:41 --batteryState charged --batteryLevel 100
xcrun simctl launch <device> com.iamjarl.Iron-Workout -screenshots -screen <screen> -weightUnit lbs
xcrun simctl io <device> screenshot appstore/raw/en/iphone-<screen>.png
```

Screens: `workout`, `home`, `stats`, `completion`, `history`, `library`, `onboarding`, `programs`, `exercises`, `superset`, `plates`, `settings`. Use an
iPhone 6.9" simulator (16 Pro Max) and a 13" iPad, with the simulator's region set to the
locale (`defaults write -g AppleLocale da_DK` through `simctl spawn`). The demo history lives in
memory and is built again on every launch, so changing locale needs no reinstall; pass
`-weightUnit kg` or `-weightUnit lbs` so the unit doesn't depend on the install's own setting.
Relaunch the app without arguments when you are done, so the simulator isn't left on demo data.

The watch screens come from the watch app's own Debug demo, on an Apple Watch Series 11 (46 mm)
simulator:

```sh
xcrun simctl launch <watch> com.iamjarl.Iron-Workout.watchkitapp -AnvilWatchDemo set -weightUnit lbs
```

States: `set`, `rest`, `paused`, `done`; the set uses `set` and `rest`. `simctl io screenshot`
cannot write into this folder (macOS refuses the simulator access to it), so capture to a
temporary folder and copy the files into `raw/`.

The iPhone Duo set comes from the iPhone Duo simulator. It has two screens, so
`simctl io screenshot` needs `--display`: `--display=1` is the outer screen and `--display=3` the
inner one (`simctl io <device> enumerate` lists them). Folded, the outer screen is lit; unfolded,
the inner screen shows the app in landscape, with the sidebar and the two-column workout. Reach
Stats from Home (launch `-screen home`, then tap Stats), because launching straight into Stats can
crash inside Swift Charts on this simulator (#115). The status bar picks up the region's time
format when the simulator boots, so reboot it after changing the region, or the English set
reads 09.41.

The posters are then composed from `manifest.json` (and `manifest-duo.json`) by a script that isn't in this repo. The
manifest records each poster's raw capture, slot, caption and caption position, so a set can be
rebuilt from it with any compositing tool.
