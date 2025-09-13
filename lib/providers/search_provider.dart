// Import necessary packages
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/repositories/book_repository.dart';
import 'package:bookfinder/providers/settings_provider.dart';

class SearchProvider extends ChangeNotifier {
  final BookRepository _bookRepository = BookRepository();
  final SettingsProvider _settingsProvider;
  Timer? _debounceTimer;

  // State variables for the UI
  List<Book> _books = [];
  bool _isLoading = false;
  bool _isFetchingMore = false;
  String _errorMessage = '';
  String _currentQuery = '';
  int _currentPage = 1;

  // Getters to access the state
  List<Book> get books => _books;
  bool get isLoading => _isLoading;
  bool get isFetchingMore => _isFetchingMore;
  String get errorMessage => _errorMessage;

  SearchProvider(this._settingsProvider);

  // Method to handle the search logic, including debouncing
  void search(String query) {
    _currentQuery = query;
    _setErrorMessage('');

    // Cancel the previous timer if one exists
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer?.cancel();
    }

    // Based on the settings, either debounce or search immediately
    if (_settingsProvider.searchMode == 'on_type') {
      // Debounce the search to prevent excessive API calls
      _debounceTimer = Timer(const Duration(milliseconds: 600), () {
        _performSearch(query, reset: true);
      });
    } else {
      // Manual mode: do nothing until the user explicitly hits "search"
    }
  }

  // A separate method for the manual "press-to-search" action
  void manualSearch(String query) {
    _currentQuery = query;
    _performSearch(query, reset: true);
  }

  // Method to load the next page of books for infinite scrolling
  Future<void> loadMoreBooks() async {
    if (_isFetchingMore || _isLoading) return;
    _isFetchingMore = true;
    notifyListeners();
    try {
      await _performSearch(_currentQuery);
    } catch (e) {
      _setErrorMessage('Failed to load more books.');
    } finally {
      _isFetchingMore = false;
      notifyListeners();
    }
  }

  // Private method to handle the actual API call
  Future<void> _performSearch(String query, {bool reset = false}) async {
    if (query.isEmpty) {
      _clearState();
      return;
    }

    if (reset) {
      _setLoading(true);
      _books = [];
      _currentPage = 1;
    }

    try {
      final fetchedBooks = await _bookRepository.searchBooks(
        query,
        page: _currentPage,
      );

      _books.addAll(fetchedBooks);
      _currentPage++; // Increment page for the next request
      _setLoading(false);
    } catch (e) {
      _setLoading(false, errorMessage: 'Failed to search for books.');
    }
  }

  // Helper methods to manage state
  void _setLoading(bool value, {String errorMessage = ''}) {
    _isLoading = value;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  void _setErrorMessage(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearState() {
    _books = [];
    _isLoading = false;
    _isFetchingMore = false;
    _errorMessage = '';
    _currentPage = 1;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}