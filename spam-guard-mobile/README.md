# Spam Guard Mobile

Real-time SMS spam detection Android app built with Flutter. Intercepts incoming SMS messages and uses machine learning to detect spam, showing popup alerts when spam is detected.

## Features

- ✅ Real-time SMS interception
- ✅ Machine learning spam detection (using trained scikit-learn model)
- ✅ Popup alerts for detected spam
- ✅ System notifications
- ✅ Statistics tracking
- ✅ Configurable spam threshold
- ✅ Works entirely offline (no backend needed)

## Project Structure

```
spam-guard-mobile/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── spam_detector_service.dart  # ML model inference
│   ├── services/
│   │   ├── sms_service.dart        # SMS monitoring service
│   │   └── model_converter.py      # Model conversion script
│   ├── ui/
│   │   ├── home_screen.dart         # Main screen
│   │   ├── settings_screen.dart    # Settings
│   │   └── popup_alert.dart        # Spam alert UI
│   └── utils/
│       └── text_cleaner.dart        # Text preprocessing
├── android/
│   └── app/src/main/
│       ├── kotlin/com/spamguard/
│       │   ├── MainActivity.kt     # Flutter activity
│       │   └── SmsReceiver.kt     # SMS BroadcastReceiver
│       └── AndroidManifest.xml     # Permissions & receiver
└── assets/
    └── models/
        └── spam_model.json         # Converted model parameters
```

## Setup Instructions

### Prerequisites

1. **Flutter SDK** (3.0.0 or higher)
   ```bash
   flutter --version
   ```

2. **Android Studio** with Android SDK
   - Android SDK 21+ (Android 5.0+)
   - Kotlin support

3. **Model Conversion** (one-time)
   ```bash
   cd lib/services
   python model_converter.py
   ```
   This converts the scikit-learn model from `sms-spam` project to JSON format.

### Installation

1. **Clone/Navigate to project**
   ```bash
   cd spam-guard-mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Ensure model file exists**
   - The model converter should have created `assets/models/spam_model.json`
   - If not, run the converter script first

4. **Build and run**
   ```bash
   flutter run
   ```

## Permissions

The app requires the following Android permissions:
- `RECEIVE_SMS` - To intercept incoming SMS
- `READ_SMS` - To read SMS content
- `POST_NOTIFICATIONS` - To show spam alerts

These are automatically requested when the app starts.

## How It Works

1. **SMS Interception**: Android `BroadcastReceiver` listens for incoming SMS
2. **Text Preprocessing**: Message text is cleaned (lowercase, URL masking, etc.)
3. **Spam Detection**: TF-IDF vectorization + Logistic Regression (reimplemented in Dart)
4. **Alert**: If spam detected, shows system notification and optional popup

## Model Details

The spam detection model uses:
- **TF-IDF Vectorization** with unigrams and bigrams
- **Feature Selection** (top 3000 features via chi²)
- **Logistic Regression** classifier
- **Accuracy**: ~98% on test set
- **F1-Score**: ~94%

Model parameters are extracted from the trained scikit-learn model and reimplemented in Dart for on-device inference.

## Usage

1. **Launch the app**
2. **Grant SMS permissions** when prompted
3. **Toggle monitoring** to start/stop spam detection
4. **Receive spam alerts** when spam SMS is detected
5. **Adjust settings** for spam threshold and notifications

## Testing

Use the "Test Detection" button on the home screen to verify the model is working correctly.

## Troubleshooting

### Model not loading
- Ensure `assets/models/spam_model.json` exists
- Check that the model converter script ran successfully
- Verify the file is included in `pubspec.yaml` assets

### SMS not intercepted
- Check Android permissions are granted
- Verify `SmsReceiver` is registered in `AndroidManifest.xml`
- Test on a real device (emulator may not receive SMS)

### Build errors
- Run `flutter clean` and `flutter pub get`
- Ensure Kotlin is properly configured in Android project
- Check Android SDK version compatibility

## Development Notes

- The model is reimplemented in Dart (not using TFLite) for simplicity
- SMS interception requires Android 5.0+ (API 21+)
- The app works entirely offline - no internet connection needed
- Model inference is fast (<50ms per message)

## Future Enhancements

- [ ] Email spam detection
- [ ] Block spam messages automatically
- [ ] Spam message history/log
- [ ] Whitelist/blacklist contacts
- [ ] iOS support (with limitations)

## License

This project is part of the SMS Spam Detection system.

