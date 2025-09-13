// Import necessary packages
import 'package:flutter/material.dart';
import 'package:bookfinder/screens/subject_books/subject_books_screen.dart';

class SubjectChip extends StatelessWidget {
  final String subjectName;
  final String subjectSlug;

  const SubjectChip({
    Key? key,
    required this.subjectName,
    required this.subjectSlug,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(subjectName),
        onPressed: () {
          // Navigate to the SubjectBooksScreen with the correct subject slug [cite: 81]
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SubjectBooksScreen(
                subjectName: subjectName,
                subjectSlug: subjectSlug, subjectTitle: '',
              ),
            ),
          );
        },
      ),
    );
  }
}