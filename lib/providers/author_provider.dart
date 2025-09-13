// Import necessary packages
import 'package:flutter/foundation.dart';
import 'package:bookfinder/models/author.dart';
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/repositories/author_repository.dart';

class AuthorProvider extends ChangeNotifier {
  final AuthorRepository _authorRepository = AuthorRepository();

  // State variables for the UI
  Author? _author;
  List<Book> _works = [];
  bool _isLoading = false;
  bool _isFetchingMoreWorks = false;
  String _errorMessage = '';

  // Pagination state
  int _offset = 0;
  final int _limit = 50; // The API brief specifies a limit of 50 [cite: 173]

  // Public getters to access the state
  Author? get author => _author;
  List<Book> get works => _works;
  bool get isLoading => _isLoading;
  bool get isFetchingMoreWorks => _isFetchingMoreWorks;
  String get errorMessage => _errorMessage;

  // Method to fetch the author's details and their first page of works
  Future<void> getAuthorDetails(String authorId) async {
    _setLoading(true);
    _clearState();
    try {
      // Fetch the author's bio and photo
      final fetchedAuthor = await _authorRepository.getAuthor(authorId);
      _author = fetchedAuthor;

      // Fetch the first page of works
      await _fetchWorks(authorId, reset: true);

      _setLoading(false);
    } catch (e) {
      _setLoading(false, errorMessage: 'Failed to load author details.');
    }
  }

  // Method to load the next page of works for infinite scrolling
  Future<void> loadMoreWorks(String authorId) async {
    if (_isFetchingMoreWorks) return;
    _isFetchingMoreWorks = true;
    notifyListeners();
    try {
      await _fetchWorks(authorId);
    } catch (e) {
      _errorMessage = 'Failed to load more works.';
    } finally {
      _isFetchingMoreWorks = false;
      notifyListeners();
    }
  }

  // Private method to handle the actual fetching of works
  Future<void> _fetchWorks(String authorId, {bool reset = false}) async {
    if (reset) {
      _offset = 0;
      _works = [];
    }

    final fetchedWorks = await _authorRepository.getAuthorWorks(
      authorId,
      offset: _offset,
      limit: _limit,
    );

    _works.addAll(fetchedWorks);
    _offset += _limit;
    notifyListeners();
  }

  // Helper method to update loading and error states
  void _setLoading(bool value, {String errorMessage = ''}) {
    _isLoading = value;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  // Helper method to clear the state for a new search
  void _clearState() {
    _author = null;
    _works = [];
    _offset = 0;
    _errorMessage = '';
  }
}