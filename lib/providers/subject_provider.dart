// Import necessary packages
import 'package:flutter/material.dart';
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/repositories/subject_repository.dart';

class SubjectProvider with ChangeNotifier {
  final SubjectRepository _repository = SubjectRepository();

  // State variables for the UI
  List<Book> _books = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Pagination state
  int _offset = 0;
  // The brief specifies a limit of 25
  static const int _limit = 25;

  // Public getters to access the state
  List<Book> get books => _books;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Fixed list of popular subjects as mentioned in the brief
  static const List<String> popularSubjects = [
    'fantasy',
    'science_fiction',
    'history',
    'romance',
    'mystery_and_detective_stories',
    'children'
  ];

  // Method to fetch the initial list of books for a subject
  Future<void> fetchSubjectBooks(String subjectSlug) async {
    _isLoading = true;
    _errorMessage = '';
    _offset = 0;
    notifyListeners();

    try {
      final List<Book> newBooks = await _repository.getSubject(
        subjectSlug,
        offset: _offset,
        limit: _limit,
      );
      _books = newBooks;
    } catch (e) {
      _errorMessage = e.toString();
      _books = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Method to load more books for infinite scrolling
  Future<void> loadMoreBooks(String subjectSlug) async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    _offset += _limit;

    try {
      final List<Book> moreBooks = await _repository.getSubject(
        subjectSlug,
        offset: _offset,
        limit: _limit,
      );
      _books.addAll(moreBooks);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}