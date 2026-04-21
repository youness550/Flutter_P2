import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/ad_service.dart';

class GameProvider with ChangeNotifier {
  List<Question> _questions = [];
  int _currentLevel = 1;
  int _score = 0;
  int _coins = 0;
  int _unlockedLevels = 1;
  bool _isLoading = true;

  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  final AdService _adService = AdService();

  GameProvider() {
    _loadData();
  }

  List<Question> get questions => _questions;
  int get currentLevel => _currentLevel;
  int get score => _score;
  int get coins => _coins;
  int get unlockedLevels => _unlockedLevels;
  bool get isLoading => _isLoading;

  Future<void> _loadData() async {
    _questions = await _apiService.fetchQuestions();
    _unlockedLevels = await _storageService.getUnlockedLevels();
    _coins = await _storageService.getCoins();
    _isLoading = false;
    notifyListeners();
  }

  void startLevel(int level) {
    _currentLevel = level;
    _score = 0;
    notifyListeners();
  }

  void answerQuestion(int selectedIndex, int correctIndex) {
    if (selectedIndex == correctIndex) {
      _score += 10;
      _coins += 5;
      _storageService.setCoins(_coins);
    }
    notifyListeners();
  }

  void completeLevel() {
    if (_currentLevel >= _unlockedLevels) {
      _unlockedLevels = _currentLevel + 1;
      _storageService.setUnlockedLevels(_unlockedLevels);
    }
    _adService.showInterstitialAd();
    notifyListeners();
  }

  void loadAd() {
    _adService.loadInterstitialAd();
  }
}