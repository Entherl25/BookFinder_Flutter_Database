class Edition {
  final String key;
  final String title;
  final List<String> authors;
  final int? publishYear;
  final List<String> languages;
  final String? coverUrl;

  Edition({
    required this.key,
    required this.title,
    required this.authors,
    this.publishYear,
    this.languages = const [],
    this.coverUrl,
  });

  // A factory constructor to create an Edition instance from a JSON map
  factory Edition.fromJson(Map<String, dynamic> json) {
    // A list of author names
    final List<String> authors = (json['author_name'] as List<dynamic>?)
        ?.map((author) => author.toString())
        .toList() ??
        [];

    // A list of languages
    final List<String> languages = (json['languages'] as List<dynamic>?)
        ?.map((lang) => lang['key'].toString().split('/').last)
        .toList() ??
        [];

    // Construct the cover image URL from the cover_i field
    final String? coverUrl = json['cover_i'] != null
        ? 'https://covers.openlibrary.org/b/id/${json['cover_i']}-M.jpg'
        : null;

    return Edition(
      key: json['key'] as String,
      title: json['title'] as String,
      authors: authors,
      publishYear: json['publish_year'] as int?,
      languages: languages,
      coverUrl: coverUrl,
    );
  }
}