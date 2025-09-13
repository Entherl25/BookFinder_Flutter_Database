// The class is named 'Book' but the file is 'book_work.dart' as per the brief.
import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String title;
  final String workKey;
  final List<String> authors;
  final String? coverUrl;
  final String? firstPublishYear;
  final List<String> subjects;
  final DateTime? addedAt; // Add this field

  const Book({
    required this.title,
    required this.workKey,
    required this.authors,
    this.coverUrl,
    this.firstPublishYear,
    this.subjects = const [],
    this.addedAt, // Add this to the constructor
  });

  // A factory constructor to create a Book instance from a JSON map.
  // This factory handles the common case where 'docs' contains the book data.
  factory Book.fromJson(Map<String, dynamic> json) {
    // A list of author names can come from different fields depending on the API endpoint.
    final List<String> authors = (json['author_name'] as List<dynamic>?)
        ?.map((author) => author.toString())
        .toList() ??
        (json['authors'] as List<dynamic>?)
            ?.map((author) => (author['name'] as String))
            .toList() ??
        [];

    // A single author key to link to the author's page.
    final List<String> authorKeys = (json['author_key'] as List<dynamic>?)
        ?.map((key) => key.toString())
        .toList() ??
        (json['authors'] as List<dynamic>?)
            ?.map((author) => (author['key'] as String))
            .toList() ??
        [];

    // The Open Library API provides a cover ID (`cover_i`), which we use to build the URL.
    final String? coverUrl = json['cover_i'] != null
        ? 'https://covers.openlibrary.org/b/id/${json['cover_i']}-M.jpg'
        : null;

    return Book(
      title: json['title'] as String,
      workKey: json['key'] as String,
      authors: authors,
      coverUrl: coverUrl,
      firstPublishYear: json['first_publish_year']?.toString(),
      subjects: (json['subject'] as List<dynamic>?)
          ?.map((s) => s.toString())
          .toList() ??
          [],
      // Note: `addedAt` is not part of the Open Library API response, so it is not
      // included in this fromJson factory. It will be handled in the provider.
    );
  }
}