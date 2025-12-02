/// Text cleaning utility that matches Python preprocessing pipeline
class TextCleaner {
  /// Clean and preprocess text to match training pipeline
  /// 
  /// Steps:
  /// 1. Convert to lowercase
  /// 2. Replace URLs with 'url'
  /// 3. Replace numbers with 'num'
  /// 4. Remove punctuation (replace with space)
  /// 5. Normalize whitespace
  static String cleanText(String text) {
    String cleaned = text.toLowerCase();
    
    // Replace URLs with 'url'
    cleaned = cleaned.replaceAll(
      RegExp(r'https?://\S+|www\.\S+'),
      ' url ',
    );
    
    // Replace numbers with 'num'
    cleaned = cleaned.replaceAll(RegExp(r'\d+'), ' num ');
    
    // Remove punctuation (replace with space)
    cleaned = cleaned.replaceAll(RegExp(r'[^\w\s]'), ' ');
    
    // Normalize whitespace
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    return cleaned;
  }
}

