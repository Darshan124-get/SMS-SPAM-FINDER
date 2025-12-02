# SMS Spam Finder

A complete SMS spam detection system with machine learning model training and a real-time Android mobile app.

## 🎯 Overview

This project consists of two main components:

1. **SMS Spam Detection Model** (`sms-spam/`) - Machine learning model training and evaluation
2. **Spam Guard Mobile App** (`spam-guard-mobile/`) - Real-time Android app for spam detection

## 📁 Project Structure

```
SMS-SPAM-FINDER/
├── sms-spam/                    # ML Model Training
│   ├── data/
│   │   └── spam.csv            # Dataset (download required)
│   ├── notebooks/
│   │   └── sms_spam.ipynb      # Complete analysis notebook
│   ├── src/
│   │   ├── train.py            # Training script
│   │   ├── infer.py            # Inference script
│   │   └── diagnose.py        # Model diagnostics
│   ├── models/
│   │   └── spam_model.joblib  # Trained model
│   ├── requirements.txt
│   └── README.md
│
└── spam-guard-mobile/           # Flutter Android App
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   │   └── spam_detector_service.dart
    │   ├── services/
    │   │   ├── sms_service.dart
    │   │   └── model_converter.py
    │   ├── ui/
    │   │   ├── home_screen.dart
    │   │   ├── settings_screen.dart
    │   │   └── popup_alert.dart
    │   └── utils/
    │       └── text_cleaner.dart
    ├── android/
    │   └── app/src/main/
    │       ├── kotlin/com/spamguard/
    │       │   ├── MainActivity.kt
    │       │   └── SmsReceiver.kt
    │       └── AndroidManifest.xml
    ├── assets/
    │   └── models/
    │       └── spam_model.json
    ├── pubspec.yaml
    └── README.md
```

## 🚀 Quick Start

### Part 1: Train the ML Model

1. **Navigate to the training project:**
   ```bash
   cd sms-spam
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Download the dataset:**
   - Search for "SMS Spam Collection dataset UCI" or "spam.csv SMS Kaggle"
   - Place the CSV file in `data/spam.csv`
   - The CSV should have columns: `Category` (or `v1`) for labels and `Message` (or `v2`) for text

4. **Train the model:**
   ```bash
   python src/train.py
   ```

5. **Test inference:**
   ```bash
   python src/infer.py "WINNER! You have won a free iPhone. Click here to claim!"
   ```

### Part 2: Build the Mobile App

1. **Navigate to the mobile app:**
   ```bash
   cd spam-guard-mobile
   ```

2. **Convert the model:**
   ```bash
   python lib/services/model_converter.py
   ```

3. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run on Android device:**
   ```bash
   flutter run
   ```

## 📊 Model Performance

- **Accuracy**: 98.30%
- **F1-Score**: 93.69%
- **Spam Recall**: 95%
- **Precision**: 97%

### Model Architecture

- **Feature Extraction**: TF-IDF with unigrams and bigrams
- **Feature Selection**: SelectKBest with chi² (top 3000 features)
- **Classifier**: Logistic Regression with balanced class weights
- **Regularization**: C=2.0

## 📱 Mobile App Features

- ✅ Real-time SMS interception
- ✅ On-device spam detection (no internet required)
- ✅ Popup alerts for detected spam
- ✅ System notifications
- ✅ Statistics tracking
- ✅ Configurable spam threshold
- ✅ Simple, intuitive UI

## 🔧 Requirements

### For Model Training:
- Python 3.8+
- pandas
- scikit-learn
- matplotlib
- seaborn
- joblib
- numpy
- jupyter (optional, for notebook)

### For Mobile App:
- Flutter SDK 3.0.0+
- Android Studio
- Android SDK 21+ (Android 5.0+)
- Kotlin support
- Python 3.8+ (for model conversion)

## 📖 Detailed Documentation

### Model Training (`sms-spam/`)

See [sms-spam/README.md](sms-spam/README.md) for:
- Complete training pipeline
- Jupyter notebook walkthrough
- Model evaluation metrics
- Overfitting detection

### Mobile App (`spam-guard-mobile/`)

See [spam-guard-mobile/README.md](spam-guard-mobile/README.md) for:
- App setup instructions
- Permissions configuration
- Build troubleshooting
- Usage guide

## 🛠️ How It Works

### Training Pipeline

1. **Data Loading**: Loads SMS dataset with ham/spam labels
2. **Text Preprocessing**: 
   - Lowercase conversion
   - URL masking
   - Number masking
   - Punctuation removal
3. **Feature Engineering**: TF-IDF vectorization (unigrams + bigrams)
4. **Feature Selection**: Chi² test to select top 3000 features
5. **Model Training**: Logistic Regression with balanced class weights
6. **Evaluation**: Accuracy and F1-score on test set

### Mobile App Pipeline

1. **SMS Interception**: Android BroadcastReceiver listens for incoming SMS
2. **Text Preprocessing**: Same cleaning pipeline as training
3. **Model Inference**: 
   - TF-IDF vectorization (reimplemented in Dart)
   - Feature selection
   - Logistic Regression prediction
4. **Alert**: Shows notification if spam detected

## 🔐 Permissions

The mobile app requires:
- `RECEIVE_SMS` - To intercept incoming SMS
- `READ_SMS` - To read SMS content
- `POST_NOTIFICATIONS` - To show spam alerts

## 🧪 Testing

### Test the Model:
```bash
cd sms-spam
python src/infer.py "Your test message here"
```

### Test the Mobile App:
1. Launch the app on your Android device
2. Grant SMS permissions
3. Use the "Test Detection" button
4. Send yourself a test SMS

## 🐛 Troubleshooting

### Model Training Issues
- Ensure dataset is in correct format
- Check that all dependencies are installed
- Verify file paths are correct

### Mobile App Build Issues
- Run `flutter clean` and `flutter pub get`
- Ensure model JSON file exists in `assets/models/`
- Check Android SDK version compatibility
- Verify Kotlin is properly configured

### SMS Not Detected
- Grant SMS permissions in Android settings
- Test on a real device (not emulator)
- Verify SmsReceiver is registered in AndroidManifest.xml

## 📝 License

This project is open source and available for educational purposes.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📧 Contact

For questions or issues, please open an issue on GitHub.

## 🙏 Acknowledgments

- SMS Spam Collection Dataset (UCI/Kaggle)
- Flutter and Dart communities
- scikit-learn developers

---

**Note**: The dataset (`spam.csv`) is not included in this repository. You need to download it separately and place it in `sms-spam/data/` directory.

