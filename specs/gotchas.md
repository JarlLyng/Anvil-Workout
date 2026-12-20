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

## The home-screen widget and the shared store

**The home-screen widget opens the shared SwiftData store read-only, and only once it exists.**
Only the app creates or migrates it. When the widget could create it, the first launch after an
install raced it and crashed (#100); when it could migrate it, templates disappeared (#42). Keep
the widget's schema identical to the app's.

## The site's design system

The site serves the design system from its own origin (#112): a hash-checked copy of the files it
loads in `docs/assets/iamjarl-design@vX.Y.Z/`, never jsDelivr. A bump is a new folder, copied from
the tag and checked against the tag's `dist/sri.json`, and every page's links and `integrity`
changed to it; never a file edited in place.
