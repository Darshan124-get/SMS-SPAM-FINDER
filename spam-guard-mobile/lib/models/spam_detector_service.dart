import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../utils/text_cleaner.dart';

/// Model data structure
class ModelData {
  final Map<String, int> vocabulary;
  final List<double> idf;
  final List<String> selectedFeatures;
  final List<int> selectedIndices;
  final Map<String, double> featureCoefficients;
  final double intercept;
  final List<int> ngramRange;
  final int maxFeatures;
  final int minDf;
  final double maxDf;

  ModelData({
    required this.vocabulary,
    required this.idf,
    required this.selectedFeatures,
    required this.selectedIndices,
    required this.featureCoefficients,
    required this.intercept,
    required this.ngramRange,
    required this.maxFeatures,
    required this.minDf,
    required this.maxDf,
  });

  factory ModelData.fromJson(Map<String, dynamic> json) {
    return ModelData(
      vocabulary: Map<String, int>.from(json['vocabulary']),
      idf: List<double>.from(json['idf']),
      selectedFeatures: List<String>.from(json['selected_features']),
      selectedIndices: List<int>.from(json['selected_indices']),
      featureCoefficients: Map<String, double>.from(json['feature_coefficients']),
      intercept: (json['intercept'] as num).toDouble(),
      ngramRange: List<int>.from(json['ngram_range']),
      maxFeatures: json['max_features'] as int,
      minDf: json['min_df'] as int,
      maxDf: (json['max_df'] as num).toDouble(),
    );
  }
}

/// Spam detection result
class SpamDetectionResult {
  final bool isSpam;
  final double confidence;
  final String label;

  SpamDetectionResult({
    required this.isSpam,
    required this.confidence,
    required this.label,
  });
}

/// Spam Detector Service
/// Implements TF-IDF vectorization and Logistic Regression in Dart
class SpamDetectorService {
  static SpamDetectorService? _instance;
  ModelData? _modelData;
  bool _isLoaded = false;

  SpamDetectorService._();

  static SpamDetectorService get instance {
    _instance ??= SpamDetectorService._();
    return _instance!;
  }

  /// Load model from assets
  Future<void> loadModel() async {
    if (_isLoaded) return;

    try {
      final String jsonString = await rootBundle.loadString('assets/models/spam_model.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      _modelData = ModelData.fromJson(jsonData);
      _isLoaded = true;
    } catch (e) {
      throw Exception('Failed to load model: $e');
    }
  }

  /// Generate n-grams from text
  List<String> _generateNgrams(String text, int minN, int maxN) {
    List<String> ngrams = [];
    List<String> words = text.split(' ');
    
    for (int n = minN; n <= maxN; n++) {
      for (int i = 0; i <= words.length - n; i++) {
        ngrams.add(words.sublist(i, i + n).join(' '));
      }
    }
    
    return ngrams;
  }

  /// Calculate TF-IDF vector for text
  Map<int, double> _calculateTfIdf(String text, ModelData model) {
    // Clean text
    String cleaned = TextCleaner.cleanText(text);
    
    // Generate n-grams
    List<String> ngrams = _generateNgrams(cleaned, model.ngramRange[0], model.ngramRange[1]);
    
    // Count term frequencies
    Map<String, int> termFreq = {};
    for (String ngram in ngrams) {
      termFreq[ngram] = (termFreq[ngram] ?? 0) + 1;
    }
    
    // Calculate TF-IDF
    Map<int, double> tfIdfVector = {};
    int totalTerms = ngrams.length;
    
    for (String term in termFreq.keys) {
      if (model.vocabulary.containsKey(term)) {
        int vocabIndex = model.vocabulary[term]!;
        double tf = termFreq[term]! / totalTerms;
        double idf = model.idf[vocabIndex];
        tfIdfVector[vocabIndex] = tf * idf;
      }
    }
    
    return tfIdfVector;
  }

  /// Apply feature selection (SelectKBest)
  Map<int, double> _selectFeatures(Map<int, double> tfIdfVector, ModelData model) {
    Map<int, double> selectedVector = {};
    
    // Create mapping from original index to selected feature index
    Map<int, int> indexMap = {};
    for (int i = 0; i < model.selectedIndices.length; i++) {
      indexMap[model.selectedIndices[i]] = i;
    }
    
    // Map selected features
    for (int originalIdx in tfIdfVector.keys) {
      if (indexMap.containsKey(originalIdx)) {
        int selectedIdx = indexMap[originalIdx]!;
        selectedVector[selectedIdx] = tfIdfVector[originalIdx]!;
      }
    }
    
    return selectedVector;
  }

  /// Apply Logistic Regression
  double _logisticRegression(Map<int, double> featureVector, ModelData model) {
    double score = model.intercept;
    
    // The feature_coefficients map uses the selected feature index as key
    for (int selectedFeatureIdx in featureVector.keys) {
      String featureKey = selectedFeatureIdx.toString();
      if (model.featureCoefficients.containsKey(featureKey)) {
        score += featureVector[selectedFeatureIdx]! * model.featureCoefficients[featureKey]!;
      }
    }
    
    // Sigmoid function: 1 / (1 + exp(-score))
    // Clamp score to prevent overflow
    double clampedScore = score.clamp(-20.0, 20.0);
    return 1.0 / (1.0 + math.exp(-clampedScore));
  }

  /// Predict if text is spam
  Future<SpamDetectionResult> predict(String text) async {
    if (!_isLoaded || _modelData == null) {
      await loadModel();
    }

    final model = _modelData!;
    
    // Calculate TF-IDF
    Map<int, double> tfIdfVector = _calculateTfIdf(text, model);
    
    // Select features
    Map<int, double> selectedVector = _selectFeatures(tfIdfVector, model);
    
    // Apply Logistic Regression
    double spamProbability = _logisticRegression(selectedVector, model);
    
    bool isSpam = spamProbability >= 0.5;
    
    return SpamDetectionResult(
      isSpam: isSpam,
      confidence: spamProbability,
      label: isSpam ? 'SPAM' : 'HAM',
    );
  }

  /// Check if model is loaded
  bool get isLoaded => _isLoaded;
}

