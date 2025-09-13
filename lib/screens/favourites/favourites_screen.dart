// Import necessary packages and providers
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/favorites_provider.dart';
import 'package:bookfinder/providers/auth_provider.dart';
import 'package:bookfinder/screens/auth/sign_in_screen.dart';
import 'package:bookfinder/widgets/book_card.dart';
import 'package:bookfinder/screens/work_detail/work_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // We use a Multi-Provider Consumer to check both Auth and Favorites state
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Favorites'),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          // If signed out, show the call-to-action (CTA)
          if (!authProvider.isSignedIn) {
            return _buildSignedOutView(context);
          } else {
            // If signed in, listen to the FavoritesProvider for the list of books
            return Consumer<FavoritesProvider>(
              builder: (context, favoritesProvider, child) {
                // Show a loading indicator while fetching favorites
                if (favoritesProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Show an empty state if no favorites are found
                else if (favoritesProvider.favorites.isEmpty) {
                  return const Center(child: Text('You have no favorites yet.'));
                }

                // Display the list of favorites in reverse-addedAt order
                final sortedFavorites = favoritesProvider.favorites;
                sortedFavorites.sort((a, b) => b.addedAt!.compareTo(a.addedAt!));

                return ListView.builder(
                  itemCount: sortedFavorites.length,
                  itemBuilder: (context, index) {
                    final book = sortedFavorites[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: BookCard(
                        book: book,
                        onTap: () {
                          // Tap navigates to the WorkDetailScreen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => WorkDetailScreen(book: book),
                            ),
                          );
                        },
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

  Widget _buildSignedOutView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Sign in to view your favorites!'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // Tapping the button opens the SignInScreen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SignInScreen()),
              );
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }
}