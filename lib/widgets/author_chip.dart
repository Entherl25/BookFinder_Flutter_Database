// Import necessary packages
import 'package:flutter/material.dart';
import 'package:bookfinder/screens/author/author_screen.dart';

class AuthorChip extends StatelessWidget {
  final String authorName;
  final String? authorKey; // The author key is optional, as some books may not have one

  const AuthorChip({
    Key? key,
    required this.authorName,
    this.authorKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Chip(
        label: Text(authorName),
        // If an authorKey is available, the chip is tappable
        onPressed: authorKey != null
            ? () {
          // Navigate to the AuthorScreen using the author's key
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AuthorScreen(authorId: authorKey!),
            ),
          );
        }
            : null, // If no key, the chip is not tappable
      ),
    );
  }
}