// Import necessary packages and models
import 'package:bookfinder/models/book_work.dart';
import 'package:bookfinder/models/subject.dart';
import 'package:bookfinder/services/open_library_api.dart';

class SubjectRepository {
  final OpenLibraryApi _api = OpenLibraryApi();

  // Method to fetch a list of books for a specific subject
  Future<List<Book>> getSubject(String subjectSlug, {int offset = 0, int limit = 25}) async {
    final response = await _api.getSubject(
      subjectSlug,
      offset: offset,
      limit: limit,
    );
    if (response != null && response['works'] != null) {
      final List<dynamic> worksJson = response['works'];

      // Map each JSON object to a Book model
      final List<Book> books = worksJson.map((json) {
        // The subjects API returns a slightly different JSON structure than search.
        final List<String> authors = (json['authors'] as List<dynamic>?)
            ?.map((author) => author['name'].toString())
            .toList() ?? [];

        // Construct the cover URL from the cover_id
        final String? coverUrl = json['cover_id'] != null
            ? 'https://covers.openlibrary.org/b/id/${json['cover_id']}-M.jpg'
            : null;

        return Book(
          title: json['title'] as String,
          workKey: json['key'] as String,
          authors: authors,
          coverUrl: coverUrl,
          firstPublishYear: json['first_publish_year']?.toString(),
          // The subject works endpoint doesn't return subjects for the book itself
          subjects: [],
        );
      }).toList();
      return books;
    }
    return [];
  }
}