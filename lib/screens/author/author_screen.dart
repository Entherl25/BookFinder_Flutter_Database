// Import necessary packages and screens
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/author_provider.dart';
import 'package:bookfinder/widgets/book_card.dart';
import 'package:bookfinder/screens/work_detail/work_detail_screen.dart';

class AuthorScreen extends StatefulWidget {
  final String authorId;

  const AuthorScreen({
    Key? key,
    required this.authorId,
  }) : super(key: key);

  @override
  _AuthorScreenState createState() => _AuthorScreenState();
}

class _AuthorScreenState extends State<AuthorScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch author details as soon as the screen initializes
    final authorProvider = Provider.of<AuthorProvider>(context, listen: false);
    authorProvider.getAuthorDetails(widget.authorId);

    // Add a listener for infinite scrolling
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
      // Trigger the provider to load the next page of works
      Provider.of<AuthorProvider>(context, listen: false).loadMoreWorks(widget.authorId);
    }
  }

  @override
  Widget build(BuildContext context) {
    // We use a Consumer to listen for state changes from the AuthorProvider
    return Scaffold(
      appBar: AppBar(
        title: const Text('Author Details'),
      ),
      body: Consumer<AuthorProvider>(
        builder: (context, authorProvider, child) {
          // Display a loading indicator if the data is being fetched
          if (authorProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // Display an error message if something went wrong
          else if (authorProvider.errorMessage.isNotEmpty) {
            return Center(child: Text(authorProvider.errorMessage));
          }
          // Display the author's details and works
          else if (authorProvider.author != null) {
            return SingleChildScrollView(
              controller: _scrollController,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Author Photo and Name
                    Row(
                      children: [
                        if (authorProvider.author!.photoUrl != null)
                          CircleAvatar(
                            radius: 40,
                            backgroundImage: NetworkImage(authorProvider.author!.photoUrl!),
                          ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            authorProvider.author!.name,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Author Biography
                    if (authorProvider.author!.bio != null) ...[
                      const Text(
                        'Biography',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(authorProvider.author!.bio!),
                      const SizedBox(height: 24),
                    ],

                    // Author's Works List
                    const Text(
                      'Works',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    // Use a ListView.builder with a shrinkWrap and physics for scrolling
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: authorProvider.works.length,
                      itemBuilder: (context, index) {
                        final work = authorProvider.works[index];
                        return BookCard(
                          book: work,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WorkDetailScreen(book: work),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    // Loading indicator for infinite scrolling
                    if (authorProvider.isFetchingMoreWorks)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            );
          } else {
            // Empty state for when no author data is available
            return const Center(child: Text('No author data available.'));
          }
        },
      ),
    );
  }
}