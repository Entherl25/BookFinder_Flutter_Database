class Subject {
  final String name;
  final String slug;

  Subject({
    required this.name,
    required this.slug,
  });

  // A factory constructor to create a Subject instance from a JSON map
  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      // The 'name' is usually the subject's name, e.g., 'Fantasy'
      name: json['name'] as String,
      // The 'slug' is the URL-friendly version, e.g., 'fantasy'
      slug: json['key'].split('/').last as String,
    );
  }
}