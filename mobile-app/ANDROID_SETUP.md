# Android Setup Guide

## Configuration Complete ✅

The Android platform has been configured for Android 15 (API 35) compatibility:

### SDK Versions
- **compileSdk**: 35 (Android 15)
- **targetSdk**: 35 (Android 15)
- **minSdk**: 21 (Android 5.0+)

### Permissions Added
- Internet access
- Camera access
- Location (fine & coarse)
- Network state
- Notifications
- Wake lock & vibration

## Build & Run

1. **Clean the project:**
   ```bash
   flutter clean
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Check connected devices:**
   ```bash
   flutter devices
   ```

4. **Run on device:**
   ```bash
   flutter run
   ```

## Troubleshooting

### If build fails:

1. **Check Flutter doctor:**
   ```bash
   flutter doctor -v
   ```
   Fix any red issues, especially Android toolchain.

2. **Verify Gradle:**
   - Android Studio should have Gradle installed
   - Or install manually from: https://gradle.org/

3. **Clear Gradle cache:**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   ```

4. **Check Android SDK:**
   - Open Android Studio
   - SDK Manager → Install Android SDK Platform 35
   - Install Android SDK Build-Tools

### Common Issues:

- **"SDK location not found"**: Create `android/local.properties` with:
  ```
  sdk.dir=C:\\Users\\YourUsername\\AppData\\Local\\Android\\Sdk
  ```

- **"Gradle sync failed"**: Update Gradle wrapper in `android/gradle/wrapper/gradle-wrapper.properties`

- **"Package not found"**: Run `flutter clean` and `flutter pub get`

## Testing

The app should now deploy to your Android 15 device (V2334) successfully!


