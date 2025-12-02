"""
Diagnostic script to understand model predictions.
"""

import re
import joblib
import numpy as np
from pathlib import Path
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.feature_selection import SelectKBest


def clean_text(s):
    """Clean and preprocess text."""
    s = str(s).lower()
    s = re.sub(r'\r\n', ' ', s)
    s = re.sub(r'https?://\S+|www\.\S+', ' url ', s)  # mask URLs
    s = re.sub(r'\d+', ' num ', s)                    # mask numbers
    s = re.sub(r'[^\w\s]', ' ', s)                    # remove punctuation (replace with space)
    s = re.sub(r'\s+', ' ', s).strip()
    return s


# Load model
project_root = Path(__file__).parent.parent
model_path = project_root / "models" / "spam_model.joblib"
model = joblib.load(model_path)

# Test message
test_msg = "Congratulations! You've been selected for a free iPhone. Click here to claim: http://bit.ly/fake123"
cleaned = clean_text(test_msg)

print("Original message:")
print(test_msg)
print("\nCleaned message:")
print(cleaned)
print("\n" + "="*60)

# Get prediction
prediction = model.predict([cleaned])[0]
pred_proba = model.predict_proba([cleaned])[0]

print(f"\nPrediction: {'SPAM' if prediction == 1 else 'HAM'}")
print(f"Probability - HAM: {pred_proba[0]:.4f}, SPAM: {pred_proba[1]:.4f}")

# Inspect features
tfidf_step = model.named_steps['tfidf']
select_step = model.named_steps['select']
clf = model.named_steps['clf']

# Transform the text
X_tfidf = tfidf_step.transform([cleaned])
X_selected = select_step.transform(X_tfidf)

# Get feature names
feature_names = np.array(tfidf_step.get_feature_names_out())
mask = select_step.get_support()
selected_features = feature_names[mask]

# Get coefficients
coefs = clf.coef_[0]

# Find which features are active in this message
active_features = X_selected[0].toarray()[0]
non_zero_indices = np.where(active_features > 0)[0]

print(f"\nActive features in this message: {len(non_zero_indices)}")
print("\nTop 20 most influential features for this prediction:")
feature_contributions = []
for idx in non_zero_indices:
    feature_name = selected_features[idx]
    feature_value = active_features[idx]
    feature_coef = coefs[idx]
    contribution = feature_value * feature_coef
    feature_contributions.append((feature_name, feature_value, feature_coef, contribution))

# Sort by absolute contribution
feature_contributions.sort(key=lambda x: abs(x[3]), reverse=True)

for i, (name, val, coef, contrib) in enumerate(feature_contributions[:20], 1):
    print(f"{i:2d}. {name:30s} | value: {val:.4f} | coef: {coef:7.4f} | contrib: {contrib:7.4f}")

print(f"\nTotal contribution to SPAM class: {sum(c[3] for c in feature_contributions):.4f}")
print(f"Bias term: {clf.intercept_[0]:.4f}")
print(f"Final score (before sigmoid): {sum(c[3] for c in feature_contributions) + clf.intercept_[0]:.4f}")

