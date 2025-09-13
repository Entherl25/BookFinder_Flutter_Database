// Import necessary packages
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/work_detail_provider.dart';
import 'package:bookfinder/providers/auth_provider.dart';
import 'package:bookfinder/models/book_work.dart'; // Correctly import the Book model
import 'package:bookfinder/widgets/author_chip.dart';
import 'package:bookfinder/widgets/subject_chip.dart';
import 'package:bookfinder/screens/editions/editions_screen.dart';

class WorkDetailScreen extends StatefulWidget {
  final Book book;

  const WorkDetailScreen({
    Key? key,
    required this.book,
  }) : super(key: key);

  @override
  _WorkDetailScreenState createState() => _WorkDetailScreenState();
}

class _WorkDetailScreenState extends State<WorkDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch work details as soon as the screen initializes
    final workDetailProvider = Provider.of<WorkDetailProvider>(context, listen: false);
    workDetailProvider.fetchWorkDetails(widget.book.workKey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
        actions: [
          // Favorite button
          Consumer2<AuthProvider, WorkDetailProvider>(
            builder: (context, authProvider, workDetailProvider, child) {
              final isFavorite = workDetailProvider.isFavorite;

              if (!authProvider.isSignedIn) {
                // If signed out, hide the button
                return const SizedBox.shrink();
              }

              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey,
                ),
                onPressed: () {
                  workDetailProvider.toggleFavorite();
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<WorkDetailProvider>(
        builder: (context, workDetailProvider, child) {
          // Display a loading indicator if the data is being fetched
          if (workDetailProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // Display an error message if something went wrong
          else if (workDetailProvider.errorMessage.isNotEmpty) {
            return Center(child: Text(workDetailProvider.errorMessage));
          }
          // Display the book's details
          else if (workDetailProvider.work != null) {
            final book = workDetailProvider.work!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Book Cover Image
                  Center(
                    child: book.coverUrl != null
                        ? Image.network(
                      book.coverUrl!,
                      height: 300,
                      fit: BoxFit.contain,
                    )
                        : const SizedBox(
                      height: 300,
                      child: Icon(Icons.book, size: 100, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title and Authors
                  Text(
                    book.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: book.authors
                        .map((authorName) => AuthorChip(authorName: authorName))
                        .toList(),
                  ),
                  const SizedBox(height: 20),

                  // Subjects
                  if (book.subjects.isNotEmpty) ...[
                    const Text(
                      'Subjects',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: book.subjects.map((subject) {
                        return SubjectChip(subjectName: subject, subjectSlug: subject.toLowerCase().replaceAll(' ', '_'));
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Description
                  if (book.firstPublishYear != null) ...[
                    Text(
                      'First Published: ${book.firstPublishYear!}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // "See all editions" button
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to EditionsScreen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditionsScreen(
                              workId: book.workKey,
                              workTitle: book.title,
                            ),
                          ),
                        );
                      },
                      child: const Text('See all editions'),
                    ),
                  ),
                ],
              ),
            );
          } else {
            // Empty state for when no work data is available
            return const Center(child: Text('No book data available.'));
          }
        },
      ),
    );
  }
}