// Import necessary packages and files
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/subject_provider.dart';
import 'package:bookfinder/widgets/book_card.dart';
import 'package:bookfinder/screens/work_detail/work_detail_screen.dart';

class SubjectBooksScreen extends StatefulWidget {
  final String subjectSlug;
  final String subjectTitle;

  const SubjectBooksScreen({
    Key? key,
    required this.subjectSlug,
    required this.subjectTitle, required String subjectName,
  }) : super(key: key);

  @override
  _SubjectBooksScreenState createState() => _SubjectBooksScreenState();
}

class _SubjectBooksScreenState extends State<SubjectBooksScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch the first page of books for the subject as soon as the screen loads
    final subjectProvider = Provider.of<SubjectProvider>(context, listen: false);
    subjectProvider.fetchSubjectBooks(widget.subjectSlug);

    // Add a listener to handle infinite scrolling
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Check if the user has scrolled to the bottom of the list
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      // Trigger the provider to load the next page
      Provider.of<SubjectProvider>(context, listen: false).loadMoreBooks(widget.subjectSlug);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectTitle),
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, subjectProvider, child) {
          // Show a loading indicator if the data is being fetched
          if (subjectProvider.isLoading && subjectProvider.books.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          // Show an error message if something went wrong
          else if (subjectProvider.errorMessage.isNotEmpty) {
            return Center(child: Text('Error: ${subjectProvider.errorMessage}'));
          }
          // Display the list of books in a grid
          else if (subjectProvider.books.isNotEmpty) {
            return GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.6,
              ),
              itemCount: subjectProvider.books.length + (subjectProvider.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                // Show a loading indicator at the bottom for infinite scrolling
                if (index == subjectProvider.books.length) {
                  return const Center(child: CircularProgressIndicator());
                }

                final book = subjectProvider.books[index];
                return BookCard(
                  book: book,
                  onTap: () {
                    // Navigate to the WorkDetailScreen when a book is tapped
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkDetailScreen(book: book),
                      ),
                    );
                  },
                );
              },
            );
          } else {
            // Show an empty state if no books are found for the subject
            return const Center(child: Text('No books found for this subject.'));
          }
        },
      ),
    );
  }
}