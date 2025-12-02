"""
Training script for SMS Spam Detection model.
Trains a Logistic Regression classifier with TF-IDF features and saves the model.
"""

import pandas as pd
import numpy as np
import re
import os
import sys
from pathlib import Path
from sklearn.model_selection import train_test_split
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.pipeline import Pipeline
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, f1_score, classification_report, confusion_matrix
from sklearn.feature_selection import SelectKBest, chi2
import joblib

# Add parent directory to path for imports
sys.path.append(str(Path(__file__).parent.parent))


def clean_text(s):
    """Clean and preprocess text."""
    s = str(s).lower()
    s = re.sub(r'\r\n', ' ', s)
    s = re.sub(r'https?://\S+|www\.\S+', ' url ', s)  # mask URLs
    s = re.sub(r'\d+', ' num ', s)                    # mask numbers
    s = re.sub(r'[^\w\s]', ' ', s)                    # remove punctuation (replace with space)
    s = re.sub(r'\s+', ' ', s).strip()
    return s


def main():
    # Get project root directory
    project_root = Path(__file__).parent.parent
    data_path = project_root / "data" / "spam.csv"
    models_dir = project_root / "models"
    model_path = models_dir / "spam_model.joblib"
    
    # Check if data file exists
    if not data_path.exists():
        print(f"Error: Dataset not found at {data_path}")
        print("Please download spam.csv and place it in the data/ directory.")
        sys.exit(1)
    
    # Create models directory if it doesn't exist
    models_dir.mkdir(exist_ok=True)
    
    print("Loading dataset...")
    # Load dataset
    # Try both column name formats
    try:
        df = pd.read_csv(data_path, encoding='latin-1')
        if 'Category' in df.columns and 'Message' in df.columns:
            df = df[['Category','Message']].rename(columns={'Category':'label','Message':'text'})
        elif 'v1' in df.columns and 'v2' in df.columns:
            df = df[['v1','v2']].rename(columns={'v1':'label','v2':'text'})
        else:
            print("Error: Expected columns 'Category'/'Message' or 'v1'/'v2' not found")
            sys.exit(1)
    except Exception as e:
        print(f"Error loading dataset: {e}")
        sys.exit(1)
    print(f"Total rows: {len(df)}")
    print(f"Class distribution:\n{df['label'].value_counts()}\n")
    
    # Preprocess
    print("Preprocessing text...")
    df['label_num'] = df['label'].map({'ham':0, 'spam':1})
    df['text_clean'] = df['text'].apply(clean_text)
    
    # Train/test split
    X = df['text_clean']
    y = df['label_num']
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.20, random_state=42, stratify=y
    )
    print(f"Train size: {len(X_train)}, Test size: {len(X_test)}\n")
    
    # Build pipeline
    print("Building and training model...")
    # Increased max_features and adjusted min_df to capture more patterns
    tfidf = TfidfVectorizer(ngram_range=(1,2), max_df=0.95, min_df=2, max_features=10000)
    
    pipe = Pipeline([
        ('tfidf', tfidf),
        ('select', SelectKBest(chi2, k=3000)),   # keep top 3000 features (increased from 2000)
        ('clf', LogisticRegression(solver='liblinear', C=2.0, random_state=42, class_weight='balanced'))
        # Increased C from 1.0 to 2.0 (less regularization)
        # Added class_weight='balanced' to handle class imbalance better
    ])
    
    # Train
    pipe.fit(X_train, y_train)
    print("Training completed!\n")
    
    # Evaluate
    print("Evaluating on test set...")
    y_pred = pipe.predict(X_test)
    acc = accuracy_score(y_test, y_pred)
    f1 = f1_score(y_test, y_pred)
    
    print(f"Test Accuracy: {acc:.4f}")
    print(f"Test F1-score: {f1:.4f}\n")
    print("Classification Report:")
    print(classification_report(y_test, y_pred, target_names=['ham','spam']))
    
    # Save model
    print(f"\nSaving model to {model_path}...")
    joblib.dump(pipe, model_path)
    print("Model saved successfully!")


if __name__ == "__main__":
    main()

