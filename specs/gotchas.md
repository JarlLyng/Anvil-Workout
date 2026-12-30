# Gotchas for one area

The gotchas in `AGENTS.md` bite on any change. These bite only when you touch one area, so read
the section before you do.

Two more live in the developer docs: `MARKETING_VERSION` must match on every target, the watch
app and watch widget included (`docs/dev/RELEASE.md`), and `LiveActivityAttributes.swift` needs
target membership on both the app and the widget extension (`docs/dev/SETUP.md`).

## The Live Activity

The Live Activity only appears because `Iron Workout/Info.plist` has `NSSupportsLiveActivities`.
Without it `Activity.request` fails, `LiveActivityService` treats that as an expected
`ActivityAuthorizationError` and leaves only a breadcrumb, so nothing looks wrong. That is how
every release through 1.9.0 shipped without it (#96). Check the Lock Screen in the simulator
after touching it.

When you check it there:

- **iOS's own log says why an activity was refused**, which the app doesn't:
  `xcrun simctl spawn <udid> log show --last 10m --predicate 'subsystem == "com.apple.activitykit"'`
- **A dimmed Lock Screen is not a bug.** Right after locking, an iPhone with Always On (such as the
  16 Pro) stops the clocks and shows a countdown as "2.––". Press Home once to wake it, and they run.
- **An activity is `.stale`, not `.active`, once its `staleDate` has passed**, which here is the end of
  a rest. Code that looks only for `.active` stops updating it. Test a second rest after the first
  one has run out with the app in the background.
- **Every launch of the app ends the running activity** (`LiveActivityService.endLeftoverActivities()`),
  so start a new workout after each rebuild.
- iOS asks on the activity itself whether to allow Live Activities. It shows without an answer.

## The home-screen widget and the shared store

**The home-screen widget opens the shared SwiftData store read-only, and only once it exists.**
Only the app creates or migrates it. When the widget could create it, the first launch after an
install raced it and crashed (#100); when it could migrate it, templates disappeared (#42). Keep
the widget's schema identical to the app's.

## The simulator

- **`xcodebuild test` shuts down the simulator you had open.** The scheme runs tests in parallel, so
  they run in clones ("Clone 1 of iPhone 17"), and the original is off afterwards (seen 2026-11-06).
  Boot it again, reinstall the app and launch it without arguments.
- **A screenshot taken right after a tap can show the screen before it.** Take one more before you
  conclude anything.
- **Measure a colour, don't judge it by eye.** Take `xcrun simctl io <udid> screenshot`, draw the PNG
  into an sRGB `CGContext` in a small Swift script and count the pixels in a rectangle. The picture is
  in pixels, three to a point on an iPhone 17. Switch with
  `xcrun simctl ui <udid> appearance light|dark`, and relaunch the app after.
- **`.tint` and the AccentColor asset reach different things.** On iOS 27 the glass buttons in a
  toolbar, such as Close on a sheet, follow `.tint`. The file picker, which UIKit draws, follows the
  asset (seen 2026-11-06). So check both when the primary changes (`docs/dev/DESIGN.md`).

## The site's design system

The site serves the design system from its own origin (#112): a hash-checked copy of the files it
loads in `docs/assets/iamjarl-design@vX.Y.Z/`, never jsDelivr. A bump is a new folder, copied from
the tag and checked against the tag's `dist/sri.json`, and every page's links and `integrity`
changed to it; never a file edited in place.
