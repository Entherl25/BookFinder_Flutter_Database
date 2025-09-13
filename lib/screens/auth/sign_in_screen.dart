// Import necessary packages
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/auth_provider.dart'; // Import the AuthProvider

class SignInScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // We use a Consumer to listen for changes in AuthProvider's state (e.g., loading, error)
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // App Logo/Title [cite: 226]
                Text(
                  'Book Finder',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Google Sign-In Button [cite: 227]
                ElevatedButton.icon(
                  onPressed: authProvider.isLoading
                      ? null // Disable button while loading
                      : () async {
                    final success = await authProvider.signInWithGoogle();
                    if (success) {
                      // On success, pop the screen to return to the previous view [cite: 229]
                      Navigator.of(context).pop();
                    } else {
                      // Show an error message if sign-in fails
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(authProvider.errorMessage)),
                      );
                    }
                  },
                  icon: const Icon(Icons.g_mobiledata),
                  label: const Text('Continue with Google'),
                ),
                const SizedBox(height: 16),

                // "Continue with Email" Button [cite: 227]
                ElevatedButton(
                  onPressed: () {
                    // This will show a dialog or navigate to a new screen for email/password form [cite: 228]
                    _showEmailSignInDialog(context, authProvider);
                  },
                  child: const Text('Continue with Email'),
                ),
                const SizedBox(height: 24),

                // Show a loading indicator if the provider is busy
                if (authProvider.isLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            );
          },
        ),
      ),
    );
  }

  // Helper method to show the email/password sign-in form
  void _showEmailSignInDialog(BuildContext context, AuthProvider authProvider) {
    final _emailController = TextEditingController();
    final _passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sign In with Email'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              if (authProvider.errorMessage.isNotEmpty)
                Text(
                  authProvider.errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: authProvider.isLoading
                  ? null
                  : () async {
                final success = await authProvider.signInWithEmail(
                  _emailController.text,
                  _passwordController.text,
                );
                if (success) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Sign In'),
            ),
          ],
        );
      },
    );
  }
}