# iQOO RGB Control — Flutter source

This is a source project, not an APK. Build it with Flutter on a computer or using GitHub Actions.

## Build APK using GitHub Actions (can be done from Android phone)
1. Extract this ZIP on your phone.
2. Create a new **public or private repository** on GitHub.
3. Upload the extracted project files and folders to the repository root. Include the hidden `.github` folder and its `workflows/build-apk.yml` file. If the GitHub mobile web page hides hidden folders, use GitHub's browser desktop mode.
4. Open the repository's **Actions** tab.
5. Select **Build Android APK**. If prompted, enable workflows, then tap **Run workflow**.
6. Wait for the workflow to finish with a green check.
7. Open the completed workflow run, scroll to **Artifacts**, and download `iQOO-RGB-Control-APK`.
8. Extract the artifact ZIP. Install `app-release.apk` on the iQOO 13. Allow installation from that source if Android asks.

The workflow generates Android project files, resolves dependencies and builds a release APK automatically.

## Local build (computer)
Install Flutter SDK and Android SDK, then run:
```sh
flutter create . --platforms=android
flutter pub get
flutter build apk --release
```
APK output:
`build/app/outputs/flutter-apk/app-release.apk`

## Compatibility notes
- Uses the `monster_halo` Flutter package (`^0.1.0`).
- The package documents Android support on Vivo/iQOO devices with Monster Halo hardware. OriginOS 7 compatibility on this specific phone still needs on-device testing.
- This initial build is for manual color/effect testing. Automatic music, notification, battery, app-launch and game triggers are not implemented yet.
- Shizuku is not used by this initial integration. No root is intended.
- Enable the phone's built-in Dynamic Light setting before testing.
