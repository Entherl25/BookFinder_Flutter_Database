// Import necessary packages and files
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/subject_provider.dart';
import 'package:bookfinder/screens/subject_books/subject_books_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Finder'),
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, subjectProvider, child) {
          // If the list of popular subjects is empty, display a message.
          if (SubjectProvider.popularSubjects.isEmpty) {
            return const Center(child: Text('No popular subjects found.'));
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Browse by Subject',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // A horizontal list of subject chips
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: SubjectProvider.popularSubjects.length,
                      itemBuilder: (context, index) {
                        final subjectName = SubjectProvider.popularSubjects[index];
                        final subjectSlug = subjectName.toLowerCase().replaceAll(' ', '_');

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: ActionChip(
                            label: Text(subjectName),
                            onPressed: () {
                              // Tapping a subject navigates to SubjectBooksScreen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SubjectBooksScreen(
                                    subjectSlug: subjectSlug,
                                    subjectTitle: subjectName, subjectName: '',
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}