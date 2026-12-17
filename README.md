# Gym Dashboard (Flutter demo)

Demo gym management app: dashboard stats, weekly check-in chart, member search, class bookings.

## Run locally
```
flutter create . --platforms=android
flutter pub get
flutter run
```

## Build APK via GitHub Actions
1. Push this repo to GitHub.
2. Open **Actions → Build Android APK** (runs on every push to main, or click *Run workflow*).
3. Download `gym-dashboard-arm64` from the run's **Artifacts**.
4. Tag a release (`git tag v1.0.0 && git push --tags`) to also attach the APK to a GitHub Release.
