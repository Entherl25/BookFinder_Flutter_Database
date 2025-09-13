// Import necessary packages and models
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/models/edition.dart';
import 'package:bookfinder/services/open_library_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class BookRepository {
  final OpenLibraryApi _api = OpenLibraryApi();

  // Method to search for books with pagination
  Future<List<Book>> searchBooks(String query, {int page = 1}) async {
    final response = await _api.searchBooks(query, page: page);
    if (response != null && response['docs'] != null) {
      final List<dynamic> booksJson = response['docs'];
      final List<Book> books = booksJson.map((json) => Book.fromJson(json)).toList();

      // Cache the search results as per the brief
      _cacheSearchResults(query, books);

      return books;
    }
    return [];
  }

  // Method to fetch a single book's details (a "work")
  Future<Book> getWork(String workKey) async {
    final response = await _api.getWorkDetails(workKey);
    if (response != null) {
      // The work details endpoint has a different structure, so we manually map it.
      return Book(
        title: response['title'] as String,
        workKey: response['key'] as String,
        authors: (response['authors'] as List<dynamic>?)
            ?.map((author) => author['author']['key'].toString()) // Get author keys
            .toList() ??
            [],
        // We'll construct the cover URL from the cover_i field
        coverUrl: response['covers']?.isNotEmpty == true
            ? 'https://covers.openlibrary.org/b/id/${response['covers'][0].toString()}-L.jpg'
            : null,
        firstPublishYear: response['first_publish_date'] as String?,
        subjects: (response['subjects'] as List<dynamic>?)
            ?.map((subject) => subject.toString())
            .toList() ??
            [],
      );
    }
    throw Exception('Work not found or API error.');
  }

  // Method to fetch all editions for a work, with pagination
  Future<List<Edition>> getEditions(String workId, {int offset = 0, int limit = 20}) async {
    final response = await _api.getEditions(
      workId,
      offset: offset,
      limit: limit,
    );
    if (response != null && response['entries'] != null) {
      final List<dynamic> editionsJson = response['entries'];
      final List<Edition> editions = editionsJson.map((json) => Edition.fromJson(json)).toList();
      return editions;
    }
    return [];
  }

  // Private method to handle caching of search results
  Future<void> _cacheSearchResults(String query, List<Book> books) async {
    final prefs = await SharedPreferences.getInstance();

    // Store recent searches (max 10, most-recent-first)
    List<String> recentSearches = prefs.getStringList('recentSearches') ?? [];
    recentSearches.remove(query); // Remove old entry to dedupe
    recentSearches.insert(0, query);
    if (recentSearches.length > 10) {
      recentSearches = recentSearches.sublist(0, 10);
    }
    await prefs.setStringList('recentSearches', recentSearches);

    // Cache first page results (summaries only) under the query key
    final List<Map<String, dynamic>> summaries = books.map((book) => {
      'title': book.title,
      'workKey': book.workKey,
      'authors': book.authors,
      'coverUrl': book.coverUrl,
    }).toList();

    // TTL of 24 hours can be handled by a more sophisticated caching layer,
    // but for this brief, we'll simply store the data.
    await prefs.setString('cache_$query', jsonEncode(summaries));
  }
}