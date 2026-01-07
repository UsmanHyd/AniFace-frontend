import 'package:flutter/material.dart';
import 'dart:io';

class AppState extends ChangeNotifier {
  File? _selectedImage;
  String _selectedMode = '';
  List<ProcessedImage> _gallery = [];
  bool _isProcessing = false;
  double _processingProgress = 0.0;
  String _processingStatus = '';

  // Getters
  File? get selectedImage => _selectedImage;
  String get selectedMode => _selectedMode;
  List<ProcessedImage> get gallery => _gallery;
  bool get isProcessing => _isProcessing;
  double get processingProgress => _processingProgress;
  String get processingStatus => _processingStatus;

  // Setters
  void setSelectedImage(File? image) {
    _selectedImage = image;
    notifyListeners();
  }

  void setSelectedMode(String mode) {
    _selectedMode = mode;
    notifyListeners();
  }

  void setProcessing(bool processing) {
    _isProcessing = processing;
    notifyListeners();
  }

  void updateProcessingProgress(double progress, String status) {
    _processingProgress = progress;
    _processingStatus = status;
    notifyListeners();
  }

  void addToGallery(ProcessedImage image) {
    _gallery.insert(0, image);
    notifyListeners();
  }

  void removeFromGallery(String id) {
    _gallery.removeWhere((image) => image.id == id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _gallery.indexWhere((image) => image.id == id);
    if (index != -1) {
      _gallery[index].isFavorite = !_gallery[index].isFavorite;
      notifyListeners();
    }
  }

  void clearGallery() {
    _gallery.clear();
    notifyListeners();
  }
}

class ProcessedImage {
  final String id;
  final String originalPath;
  final String processedPath;
  final String style;
  final DateTime createdAt;
  bool isFavorite;

  ProcessedImage({
    required this.id,
    required this.originalPath,
    required this.processedPath,
    required this.style,
    required this.createdAt,
    this.isFavorite = false,
  });
}
