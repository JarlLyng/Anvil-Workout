# Features

What Anvil Workout does, in detail, as of the newest version in `CHANGELOG.md`. Read this before
writing about a feature or changing one. Be precise and do not invent features. What the app does
**not** do is listed in `AGENTS.md` under "Features that do NOT exist"; check both.

Keep this file current: update it in the change that adds, changes or removes a feature, with the
version in brackets once it ships.

## Family Sharing

Supported. Apple's listing says "Supports Family Sharing. Up to six family members can use this
app with Family Sharing enabled." App Store Connect has no toggle for it on a paid app any more
(#60), but a paid app's purchase is still shared with the family. Say it the way Apple does.

## Programs

- Program builder: exercises, target sets, reps, weight, rest seconds, supersets, per-exercise notes
- Tags for organising and filtering programs
- Bundled library of classic programs (StrongLifts 5×5, Starting Strength, Greyskull LP, GZCLP, Upper/Lower and others), importable and then fully editable. For someone lifting in pounds, suggested weights import rounded to the nearest 5 lb

## Running a workout

- Set tracking with a rest timer and haptics on phone and watch
- A superset alternates its exercises one set at a time and rests after each round, not between its exercises
- Set types: working, warm-up, drop set, failure
- RPE per set, 1 to 10 in half steps
- Tap a pending set to enter actual weight and reps before completing it
- Previous-session reference under each pending set, showing the matching set's weight and reps, with one tap to reuse them (1.8.0)
- Weight carries from an earlier set of the same exercise in the same session; reps stay on the program target
- Plate calculator for per-side barbell loading
- Live Activity on Lock Screen and Dynamic Island: workout clock, set progress and a rest countdown (1.9.1). Every release up to and including 1.9.0 lacked `NSSupportsLiveActivities`, so iOS never showed it (#96). Do not credit 1.9.0 or earlier with it.
- Recovery prompt for a workout left running, offering to save or discard it

## After

- History with duration, calories and heart rate
- Per-exercise history and automatic personal-record detection for weight and reps
- Stats over 4, 12 or 26 weeks: totals compared with the previous period, volume, workouts or sets per week, the latest record per exercise, estimated 1RM per lift (sets of 1 to 12 reps) and sets per muscle group. Warm-up sets never count towards volume or sets
- Home-screen and watch widgets for the streak, counted in weeks in a row with a workout

## Data

- CSV export of workout history
- CSV import from Strong and Hevy, with a preview that lists what cannot be imported before anything is saved. Their exercise names ("Bench Press (Barbell)") are matched to the library when the equipment fits; the rest become custom exercises in their muscle group. Offered in Settings, in onboarding and on the home screen before the first program
- Apple Health: writes completed workouts, reads calories and heart rate when authorised

## Other surfaces

- Native iPad layout with multi-pane navigation and a two-column active workout screen. The same layout fills iPhone Duo's inner display when it is unfolded; folded, it is the iPhone layout. A workout stays on screen when the layout swaps under it (1.10.1)
- Apple Watch companion for logging sets, skipping sets and rest haptics; the workout screen fits on one screen and shows weight in the user's unit (1.9.1)
- Settings switch that turns off everything sent to Sentry: crash reports (1.9.0) and, from 1.11.0, the sessions and feature counts too. Its label is Send Anonymous Diagnostics (#130)
- Send Feedback in Settings: an email to support@iamjarl.com in the user's mail app, with the app and system version filled in, which they read before sending. Nothing is sent from the app itself (1.10.1)
