// Import necessary packages
import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenLibraryApi {
  static const String _baseUrl = 'https://openlibrary.org';

  // Base headers for all requests
  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'User-Agent': 'Book Finder Flutter App', // As per the brief, provide a User-Agent
  };

  Future<Map<String, dynamic>?> _get(String endpoint) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      // Handle API errors
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  // Search API
  Future<Map<String, dynamic>?> searchBooks(String query, {int page = 1}) async {
    final String endpoint = '/search.json?q=$query&page=$page';
    return _get(endpoint);
  }

  // Books API (Work Details)
  Future<Map<String, dynamic>?> getWorkDetails(String workKey) async {
    final String endpoint = '$workKey.json';
    return _get(endpoint);
  }

  // Editions API
  Future<Map<String, dynamic>?> getEditions(String workId, {int offset = 0, int limit = 20}) async {
    final String endpoint = '$workId/editions.json?offset=$offset&limit=$limit';
    return _get(endpoint);
  }

  // Author API
  Future<Map<String, dynamic>?> getAuthorDetails(String authorId) async {
    final String endpoint = '$authorId.json';
    return _get(endpoint);
  }

  // Author Works API
  Future<Map<String, dynamic>?> getAuthorWorks(String authorId, {int offset = 0, int limit = 50}) async {
    final String endpoint = '$authorId/works.json?offset=$offset&limit=$limit';
    return _get(endpoint);
  }

  // Subjects API
  Future<Map<String, dynamic>?> getSubject(String subjectSlug, {int offset = 0, int limit = 25}) async {
    final String endpoint = '/subjects/$subjectSlug.json?offset=$offset&limit=$limit';
    return _get(endpoint);
  }
}