// Import necessary packages and models
import 'package:bookfinder/models/author.dart';
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/services/open_library_api.dart';

class AuthorRepository {
  final OpenLibraryApi _api = OpenLibraryApi();

  // Method to fetch a single author's details by their ID
  Future<Author> getAuthor(String authorId) async {
    final response = await _api.getAuthorDetails(authorId);
    if (response != null) {
      // Map the JSON response to your Author model
      return Author.fromJson(response);
    }
    throw Exception('Author not found or API error.');
  }

  // Method to fetch a list of an author's works, with pagination
  Future<List<Book>> getAuthorWorks(String authorId, {int offset = 0, int limit = 50}) async {
    final response = await _api.getAuthorWorks(
      authorId,
      offset: offset,
      limit: limit,
    );
    if (response != null && response['entries'] != null) {
      // The API returns works in an 'entries' field
      final List<dynamic> worksJson = response['entries'];

      // Map each JSON entry to a Book model
      final List<Book> works = worksJson.map((json) {
        // The works endpoint returns slightly different JSON than search results.
        // We'll map the fields accordingly.
        return Book(
          title: json['title'] as String,
          workKey: json['key'] as String,
          authors: (json['authors'] as List<dynamic>?)
              ?.map((author) => author['name'].toString())
              .toList() ?? [],
          coverUrl: json['cover_i'] != null
              ? 'https://covers.openlibrary.org/b/id/${json['cover_i']}-M.jpg'
              : null,
          firstPublishYear: json['first_publish_year']?.toString(),
          // The works endpoint doesn't have subjects, so this will be empty
          subjects: [],
        );
      }).toList();
      return works;
    }
    return [];
  }
}