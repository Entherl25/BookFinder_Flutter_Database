// Import necessary packages and files
import 'package:flutter/material.dart';
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/repositories/book_repository.dart';
import 'package:bookfinder/providers/favorites_provider.dart';

class WorkDetailProvider with ChangeNotifier {
  final BookRepository _bookRepository = BookRepository();
  final FavoritesProvider _favoritesProvider;

  Book? _work;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isFavorite = false;

  WorkDetailProvider(this._favoritesProvider);

  // Getters for the UI to consume
  Book? get work => _work;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isFavorite => _isFavorite;

  // Method to fetch the full work details
  Future<void> fetchWorkDetails(String workKey) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final Book fetchedWork = await _bookRepository.getWork(workKey);
      _work = fetchedWork;
      // After fetching the work, check if it's a favorite
      _checkIfFavorite();
    } catch (e) {
      _errorMessage = 'Failed to load book details: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Method to toggle the favorite status
  void toggleFavorite() {
    if (_work == null) return;

    // Optimistic UI update
    _isFavorite = !_isFavorite;
    notifyListeners();

    if (_isFavorite) {
      // If now a favorite, add to Firestore
      _favoritesProvider.addFavorite(_work!);
    } else {
      // If no longer a favorite, remove from Firestore
      _favoritesProvider.removeFavorite(_work!.workKey);
    }
  }

  // Method to check if the current work is in the favorites list
  void _checkIfFavorite() {
    if (_work == null) return;
    _isFavorite = _favoritesProvider.favorites.any((fav) => fav.workKey == _work!.workKey);
    notifyListeners();
  }
}