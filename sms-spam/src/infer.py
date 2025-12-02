"""
Inference script for SMS Spam Detection model.
Loads a saved model and makes predictions on SMS text.
"""

import re
import sys
import argparse
from pathlib import Path
import joblib


def clean_text(s):
    """Clean and preprocess text."""
    s = str(s).lower()
    s = re.sub(r'\r\n', ' ', s)
    s = re.sub(r'https?://\S+|www\.\S+', ' url ', s)  # mask URLs
    s = re.sub(r'\d+', ' num ', s)                    # mask numbers
    s = re.sub(r'[^\w\s]', ' ', s)                    # remove punctuation (replace with space)
    s = re.sub(r'\s+', ' ', s).strip()
    return s


def predict_spam(text, model_path=None):
    """
    Predict if a text message is spam or ham.
    
    Args:
        text: SMS text to classify
        model_path: Path to saved model (default: models/spam_model.joblib)
    
    Returns:
        str: "SPAM" or "HAM"
    """
    # Get project root directory
    project_root = Path(__file__).parent.parent
    
    if model_path is None:
        model_path = project_root / "models" / "spam_model.joblib"
    else:
        model_path = Path(model_path)
    
    # Check if model exists
    if not model_path.exists():
        raise FileNotFoundError(
            f"Model not found at {model_path}. "
            "Please train the model first using train.py"
        )
    
    # Load model
    model = joblib.load(model_path)
    
    # Clean and predict
    text_clean = clean_text(text)
    prediction = model.predict([text_clean])[0]
    
    return "SPAM" if prediction == 1 else "HAM"


def main():
    parser = argparse.ArgumentParser(
        description="Predict if an SMS message is spam or ham"
    )
    parser.add_argument(
        "text",
        nargs="?",
        help="SMS text to classify (if not provided, will read from stdin)"
    )
    parser.add_argument(
        "--model",
        type=str,
        default=None,
        help="Path to saved model (default: models/spam_model.joblib)"
    )
    
    args = parser.parse_args()
    
    # Get text input
    if args.text:
        text = args.text
    else:
        # Read from stdin
        print("Enter SMS text (press Ctrl+D or Ctrl+Z to finish):")
        try:
            text = sys.stdin.read().strip()
        except KeyboardInterrupt:
            print("\nCancelled.")
            sys.exit(0)
    
    if not text:
        print("Error: No text provided.")
        sys.exit(1)
    
    # Make prediction
    try:
        result = predict_spam(text, args.model)
        print(f"\nInput: {text}")
        print(f"Prediction: {result}")
    except FileNotFoundError as e:
        print(f"Error: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error during prediction: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()

