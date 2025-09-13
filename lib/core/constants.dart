class AppConstants {
  // Open Library API Base URLs
  static const String openLibraryApiUrl = 'https://openlibrary.org';
  static const String coversApiUrl = 'https://covers.openlibrary.org';

  // User-Agent header as specified by the brief
  static const String userAgent = 'Book Finder Flutter App/1.0.0 (+https://github.com/your-username/your-repo)';

  // Cover image sizes
  static const String coverSizeSmall = 'S';
  static const String coverSizeMedium = 'M';
  static const String coverSizeLarge = 'L';

  // Fixed list of popular subject slugs for the Home Screen
  static const List<String> popularSubjects = [
    'fantasy',
    'science_fiction',
    'history',
    'romance',
    'mystery_and_detective_stories',
    'children'
  ];
}