// Import necessary packages
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/search_provider.dart';
import 'package:bookfinder/widgets/book_card.dart';
import 'package:bookfinder/screens/work_detail/work_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Add a listener to the scroll controller for infinite loading
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Check if the user has scrolled to the bottom of the list
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      // Trigger the provider to load more data if a search is active
      Provider.of<SearchProvider>(context, listen: false).loadMoreBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Books'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search books, authors, ISBN...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    // Manual search trigger
                    Provider.of<SearchProvider>(context, listen: false).manualSearch(_searchController.text);
                  },
                ),
              ),
              onChanged: (query) {
                // Debounced search trigger (controlled by settings)
                Provider.of<SearchProvider>(context, listen: false).search(query);
              },
            ),
          ),
        ),
      ),
      body: Consumer<SearchProvider>(
        builder: (context, searchProvider, child) {
          // Display a loading indicator if the data is being fetched for the first time
          if (searchProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // Display an error message if something went wrong
          else if (searchProvider.errorMessage.isNotEmpty) {
            return Center(child: Text(searchProvider.errorMessage));
          }
          // Display an empty state if no results are found
          else if (searchProvider.books.isEmpty) {
            return const Center(child: Text('No results found.'));
          }
          // Display the search results
          else {
            return GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.6,
              ),
              itemCount: searchProvider.books.length + (searchProvider.isFetchingMore ? 1 : 0),
              itemBuilder: (context, index) {
                // Show a loading indicator at the end of the list for infinite scrolling
                if (index == searchProvider.books.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final book = searchProvider.books[index];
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
          }
        },
      ),
    );
  }
}