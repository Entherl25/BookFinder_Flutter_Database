class Env {
  // Flag to toggle search-on-type behavior.
  // This could be set via build flavors in a real-world app.
  static const bool isSearchOnTypeEnabled = true;

  // The app name and version for the User-Agent header, as specified in the brief.
  // This could be dynamically fetched from pubspec.yaml.
  static const String appName = 'Book Finder';
  static const String appVersion = '1.0.0';
  static const String contactInfo = '+https://github.com/your-username/your-repo';
}