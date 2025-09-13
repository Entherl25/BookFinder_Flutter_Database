// Import necessary packages
import 'package:flutter/foundation.dart';
import 'package:bookfinder/models/edition.dart';
import 'package:bookfinder/repositories/book_repository.dart';

class EditionsProvider extends ChangeNotifier {
  final BookRepository _bookRepository = BookRepository();

  // State variables for the UI
  List<Edition> _editions = [];
  bool _isLoading = false;
  bool _isFetchingMore = false;
  String _errorMessage = '';

  // Data for client-side filtering
  Set<String> _allLanguages = {};
  Set<int> _allPublishYears = {};

  // Pagination state
  int _offset = 0;
  final int _limit = 20; // The API brief suggests a limit of 20 [cite: 153]

  // Public getters to access the state
  List<Edition> get editions => _editions;
  bool get isLoading => _isLoading;
  bool get isFetchingMore => _isFetchingMore;
  String get errorMessage => _errorMessage;
  Set<String> get allLanguages => _allLanguages;
  Set<int> get allPublishYears => _allPublishYears;

  // Method to fetch the initial page of editions for a work
  Future<void> fetchEditions(String workId) async {
    _setLoading(true);
    _clearState();
    try {
      await _loadEditions(workId);
      _setLoading(false);
    } catch (e) {
      _setLoading(false, errorMessage: 'Failed to load editions.');
    }
  }

  // Method to load the next page of editions for infinite scrolling
  Future<void> loadMoreEditions(String workId) async {
    if (_isFetchingMore) return;
    _isFetchingMore = true;
    notifyListeners();
    try {
      await _loadEditions(workId);
    } catch (e) {
      _errorMessage = 'Failed to load more editions.';
    } finally {
      _isFetchingMore = false;
      notifyListeners();
    }
  }

  // Private method to handle the actual fetching and state updates
  Future<void> _loadEditions(String workId) async {
    // Fetch editions from the repository
    final fetchedEditions = await _bookRepository.getEditions(
      workId,
      offset: _offset,
      limit: _limit,
    );

    // Add new editions to the main list
    _editions.addAll(fetchedEditions);

    // Update the sets for languages and years for client-side filtering [cite: 160]
    for (var edition in fetchedEditions) {
      _allLanguages.addAll(edition.languages);
      if (edition.publishYear != null) {
        _allPublishYears.add(edition.publishYear!);
      }
    }

    // Update the offset for the next page
    _offset += _limit;

    // Notify listeners that the data has changed
    notifyListeners();
  }

  // Helper method to manage loading and error states
  void _setLoading(bool value, {String errorMessage = ''}) {
    _isLoading = value;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  // Helper method to clear the state for a new search
  void _clearState() {
    _editions = [];
    _offset = 0;
    _errorMessage = '';
    _allLanguages = {};
    _allPublishYears = {};
  }
}