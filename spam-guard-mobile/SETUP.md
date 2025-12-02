# Setup Guide

## Quick Start

1. **Convert Model** (one-time, if not already done):
   ```bash
   cd lib/services
   python model_converter.py
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run on Device**:
   ```bash
   flutter run
   ```

## Important Notes

### SharedPreferences Communication

The SMS receiver (Android native) and Flutter app communicate via SharedPreferences. If you encounter issues with SMS not being detected:

1. **Verify permissions**: The app must have SMS read/receive permissions
2. **Check receiver registration**: Ensure `SmsReceiver` is registered in `AndroidManifest.xml`
3. **Test on real device**: SMS interception doesn't work on emulators

### Model File

Ensure `assets/models/spam_model.json` exists. If missing:
- Run the model converter script
- Verify the file is listed in `pubspec.yaml` under `assets:`

### Build Requirements

- **Flutter SDK**: 3.0.0+
- **Android SDK**: 21+ (Android 5.0+)
- **Kotlin**: 1.9.0+
- **Gradle**: 8.1.0+

## Testing

1. **Test Detection**: Use the "Test Detection" button on home screen
2. **Test SMS**: Send yourself a test SMS (spam message) and verify alert appears
3. **Check Logs**: Use `flutter logs` to see debug output

## Troubleshooting

### SMS Not Detected

If SMS are not being intercepted:
- Check Android permissions in Settings > Apps > Spam Guard > Permissions
- Verify `SmsReceiver` is in `AndroidManifest.xml`
- Test on a real Android device (not emulator)
- Check logs: `adb logcat | grep -i spam`

### Model Not Loading

- Verify `spam_model.json` exists in `assets/models/`
- Check file size (should be several MB)
- Run model converter again if needed

### Build Errors

```bash
flutter clean
flutter pub get
cd android && ./gradlew clean
cd .. && flutter run
```

## Next Steps

After basic functionality works:
1. Test with real spam messages
2. Adjust spam threshold in settings
3. Verify notifications appear
4. Check statistics are updating

