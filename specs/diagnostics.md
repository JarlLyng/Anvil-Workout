# Diagnostics

What Anvil Workout sends to Sentry, version by version, and the rules for changing it or writing
about it. Read this before you touch `DiagnosticsService`, move to a new version of the
IAMJARLDiagnostics package or sentry-cocoa, or write any privacy claim on the site, in the privacy
policy or in App Store text.

The only outbound traffic is Sentry, all of it defined in `DiagnosticsService` and, from 1.12.0,
the shared IAMJARLDiagnostics package it uses (#140). Diagnostics are on by default and can be turned off in
Settings; that rule, and the rest of what the app does not do, is in `AGENTS.md` under "Features
that do NOT exist".

## What each version sends

- **Up to 1.10.1:** crash, hang and error reports only, with no workout names or numbers in breadcrumbs. These reports carry a per-installation identifier, so never call 1.10.1 or earlier "anonymous". 1.8.0 and earlier also sent a session record on every launch, and workout breadcrumbs carrying program and exercise names.
- **From 1.11.0 (#129, #130):** anonymous by recipe. One shared user, `anonymous`, no installation ID, device ID or vendor-ID hash, and the SDK's `INSTALLATION` file pinned to the shared user. It adds crash-free sessions, MetricKit diagnostics and exactly three counts: `workout.finished`, `set.completed` (`source` phone or watch) and `import.finished` (`source` strong or hevy).
- **Never sent:** nothing from the user's data, so no names, weights, reps, notes or record IDs. No performance tracing, screenshots or view hierarchy in release builds. Only call 1.11.0 and later anonymous.
- **From 1.12.0 (#140):** the same as 1.11.0, through the shared IAMJARLDiagnostics package pinned to an exact version. An archive whose app has no Sentry URL fails on Xcode Cloud.
- **Random IDs remain.** Every session still has a random `sid`, and reports and counts carry the launch's random `trace_id`; both are new on every launch. So copy says nothing identifies the user or the device, never that there is no ID at all (#132).

## Gotchas

- **Anonymous is a recipe, not Sentry's default.** Out of the box sentry-cocoa sends an installation ID as the user, as every session's `did` and on every metric. The recipe lives in the IAMJARLDiagnostics package, which pins sentry-cocoa. After moving to a new version of either, rerun the envelope test in `docs/dev/SETUP.md` before shipping.
- **Privacy copy must match what the SDK sends.** Before writing any privacy claim on the site or in the privacy policy, read `DiagnosticsService.swift`, the IAMJARLDiagnostics version it pins, and every `addBreadcrumb`, `setExtra` and `capture` call. Site copy describes the **released** app, not `main`: Pages deploys `main` at once, so change privacy copy only when the release carrying the change is live. The site once said "no workout data" while three breadcrumbs sent program and exercise names, and "only on crash" while session tracking reported every launch.
