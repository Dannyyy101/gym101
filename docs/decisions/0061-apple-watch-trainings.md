# 0061: Trainings on Apple Watch

- **Date:** 2026-12-10
- **Status:** Accepted, opening the watch app from the iPhone added in [0062](0062-start-trainings-with-or-without-apple-watch.md)
- **Extends:** [0031](0031-running-workouts-from-templates.md) (the running workout is no longer on one device only)
- **Replaces parts of:** [0038](0038-reading-apple-health-in-the-app.md) ("writes nothing to Apple Health": trainings run on Apple Watch are saved there)

## Context

Trainings should run on Apple Watch (epic #47): a watchOS app (#48) that starts a training from a template and logs sets (#49), keeps the running training the same on iPhone and Apple Watch (#50), and records heart rate and energy during the training and saves it to Apple Health (#51).

## Decision

- **A watchOS app in the same Xcode project.** Target `Gym101Watch` (single-target watch app, bundle id `com.gym101.Gym101.watchkitapp`, watchOS 11), embedded in the iOS app. It needs the iPhone app (`WKRunsIndependentlyOfCompanionApp = NO`). Code both apps use lives in `ios/Shared/`, a folder in both targets: the values of a running training (`TemplateSetValue`, `ActiveSetValue`, `ActiveExerciseValue`, …), `SetNumbering`, `SetValueFormat`, `ElapsedTimeFormat`, and the link to the other device.
- **The watch gets its data from the iPhone, not from the backend.** It doesn't sign in and doesn't sync. The iPhone sends the data over Watch Connectivity (`TrainingLink`), and the watch can still start and run trainings while the iPhone is away:
  - **Catalog** (`TrainingCatalog`): every template with exercises, sorted by name, each already prefilled with the values of the last time like `WorkoutStarter` does it, plus the name and tracking type of their exercises. The iPhone builds it again after every save of its local data (for example an edited template, a finished workout, or a sync) and sends it as the application context if it changed. Watch Connectivity keeps it on the watch across launches.
  - **Running training** (`TrainingState`): the whole training (`RunningTraining`, the same values as `ActiveWorkoutRecord`), its status (`running`, `finished`, `discarded`), when it was last changed, and its exercises. Every change on either device sends the whole state as the application context (only the latest is kept, read again at launch), as a message right away while the other app is reachable, and, once the training has ended, as queued user info so the end isn't lost.
- **The later change wins** (`TrainingMerge`). Each device stores when its training was last changed (`ActiveWorkoutRecord.changedAt` on iPhone, the saved state on the watch). A received running training replaces the local one if it was changed later, also if it is a different training. A training that has ended is always taken over. Each device remembers the ids of its last 50 ended trainings (`EndedTrainings`) and ignores late messages about them.
- **Only the iPhone saves workouts.** A training finished on the watch is sent as `finished`. The iPhone saves it with `WorkoutFinisher`, using the time it ended on the watch, and its sync sends it to the server, once. A finished training without a checked-off set counts as discarded.
- **Watch screens follow Apple's Workout app.** No training running: the list of templates, and tapping one starts it. With no catalog yet, the list says "Open gym101 on iPhone"; with no templates, it says "No Templates". While a training runs, there are two pages, swiped sideways:
  - Left, the controls: "Finish" and "Discard". These ask for confirmation the same way the iPhone does (decision 0031).
  - Right, the sets, which open first at the first set not yet checked off: time, name, heart rate and energy, the rest timer with "Skip", and every exercise with its sets. Tapping a set opens a stepper for each of its values. The button on the row checks the set off, and the rest timer starts like on the iPhone.
- **A HealthKit workout session runs on the watch while a training runs there** (`WorkoutSession`): a traditional strength training, indoor, starting at the training's start. It measures heart rate and active energy. When the training is finished, on either device, the watch saves the workout to Apple Health. When it is discarded, the watch discards the workout. A session can only start while the watch app is open, so a training started on the iPhone gets its session once the watch app is opened. If watchOS relaunches the app during a session, the app takes the session back over. The watch asks for write access to workouts and read access to heart rate and active energy, and has the background mode `workout-processing`.

## Consequences

- Trainings run only on the iPhone, without the watch app opened, are not saved to Apple Health; that is #46.
- The iPhone doesn't open the watch app when a training starts there (added in [0062](0062-start-trainings-with-or-without-apple-watch.md)).
- If both devices start different trainings at almost the same time, the one started later replaces the other, and the other one's checked-off sets are lost.
- Concurrent changes to the same training on both devices are not merged: the later one replaces the whole training.
- The watch can't add sets or exercises. The rest timer has no vibration when it ends, like on the iPhone (decision 0031).
- The watch uses the system font and colors, not Inter Display (decision 0060).
- Signing the watch app for a device needs the HealthKit capability on its App ID (`com.gym101.Gym101.watchkitapp`).
