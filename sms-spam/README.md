# SMS Spam Detection

## Overview

Build a classifier that reads SMS text and predicts spam (1) or ham/not-spam (0) using TF-IDF features, evaluate on a hold-out test set (Accuracy & F1), and inspect for overfitting.

## What This Project Does

- Loads labeled SMS messages (label: ham or spam)
- Cleans & preprocesses text (lowercasing, optional extra cleaning)
- Converts text into numeric features using TF-IDF (unigrams + bigrams)
- Optionally reduces features with SelectKBest (chi²) to avoid noisy features
- Trains classifiers (Logistic Regression, optionally Random Forest)
- Evaluates with Accuracy and F1-score on a held-out test set
- Visualizes learning curves to detect overfitting and suggests mitigation
- Inspects most informative features for interpretability
- Saves the final model for inference

## Installation

Install the required packages:

```bash
pip install -r requirements.txt
```

## Dataset

Download the SMS Spam Collection dataset:
- Search for "SMS Spam Collection dataset UCI" or "spam.csv SMS Kaggle"
- The common CSV contains columns `v1` (label: "ham"/"spam") and `v2` (message text)
- Place the downloaded file as `data/spam.csv`

## Folder Structure

```
sms-spam/
├─ data/
│  └─ spam.csv            # raw dataset (download and place here)
├─ notebooks/
│  └─ sms_spam.ipynb      # complete analysis notebook
├─ src/
│  └─ train.py            # training script
│  └─ infer.py            # inference script
├─ models/
│  └─ spam_model.joblib   # saved model (created after training)
├─ requirements.txt
└─ README.md
```

## Usage

### Jupyter Notebook

Open and run the cells in `notebooks/sms_spam.ipynb` for the complete analysis including:
- Data loading and preprocessing
- Model training and evaluation
- Learning curves for overfitting detection
- Feature importance inspection
- Model comparison (Logistic Regression vs Random Forest)

### Training Script

Train the model using the script:

```bash
python src/train.py
```

This will:
- Load and preprocess the data
- Train the model
- Evaluate on test set
- Save the model to `models/spam_model.joblib`

### Inference Script

Use the saved model to make predictions:

```bash
python src/infer.py "Your SMS text here"
```

Or use it programmatically:

```python
from src.infer import predict_spam

result = predict_spam("WINNER! You have won a free ticket. Claim now!")
print(result)  # SPAM or HAM
```

## Model Details

- **Feature Extraction**: TF-IDF with unigrams and bigrams
- **Feature Selection**: SelectKBest with chi² (top 2000 features)
- **Primary Classifier**: Logistic Regression (C=1.0, solver='liblinear')
- **Alternative**: Random Forest (with GridSearchCV)
- **Evaluation Metrics**: Accuracy and F1-score
- **Train/Test Split**: 80/20 (stratified)

## Interpreting Overfitting

Compare train F1 (or CV F1) vs test F1:
- If train >> test → overfitting
- If both low → underfitting

Use learning curve: if validation F1 increases with more data, collecting more labeled examples can help.

Common fixes:
- Increase regularization (smaller C for LogisticRegression)
- Reduce TF-IDF dimensionality (max_features, increase min_df) or use SelectKBest
- Use cross-validation + grid search to pick hyperparams
- Use a simpler model
- Add more training data or use data augmentation
- For RandomForest: limit max_depth, increase min_samples_leaf

