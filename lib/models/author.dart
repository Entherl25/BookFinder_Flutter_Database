class Author {
  final String key;
  final String name;
  final String? bio; // The bio might be null, so it's a nullable string
  final String? photoUrl; // The photo URL is also optional

  Author({
    required this.key,
    required this.name,
    this.bio,
    this.photoUrl,
  });

  // A factory constructor to create an Author instance from a JSON map
  // This is a common pattern for API responses
  factory Author.fromJson(Map<String, dynamic> json) {
    // Open Library API can have different structures for author data
    // This handles the primary case from the authors API
    String? authorBio;
    if (json['bio'] is String) {
      authorBio = json['bio'];
    } else if (json['bio'] is Map && json['bio']['value'] is String) {
      authorBio = json['bio']['value'];
    }

    // Construct the photo URL. The Open Library API provides a photo ID
    final String? photoId = json['photos']?.isNotEmpty == true ? json['photos'][0].toString() : null;
    final String? photoUrl = photoId != null
        ? 'https://covers.openlibrary.org/a/id/$photoId-L.jpg'
        : null;

    return Author(
      key: json['key'],
      name: json['name'],
      bio: authorBio,
      photoUrl: photoUrl,
    );
  }
}