// Import necessary packages
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Use a Consumer to access the SettingsProvider
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Search Mode Toggle
                Text(
                  'Search Mode',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                RadioListTile<String>(
                  title: Text('Search-on-type (Debounced)'),
                  value: 'on_type',
                  groupValue: settingsProvider.searchMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsProvider.setSearchMode(value);
                    }
                  },
                ),
                RadioListTile<String>(
                  title: Text('Press-to-search (Manual)'),
                  value: 'manual',
                  groupValue: settingsProvider.searchMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsProvider.setSearchMode(value);
                    }
                  },
                ),

                // 2. Cover Size Radio Buttons
                SizedBox(height: 24),
                Text(
                  'Cover Size',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('Small'),
                        value: 'S',
                        groupValue: settingsProvider.coverSize,
                        onChanged: (value) {
                          if (value != null) {
                            settingsProvider.setCoverSize(value);
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('Medium'),
                        value: 'M',
                        groupValue: settingsProvider.coverSize,
                        onChanged: (value) {
                          if (value != null) {
                            settingsProvider.setCoverSize(value);
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('Large'),
                        value: 'L',
                        groupValue: settingsProvider.coverSize,
                        onChanged: (value) {
                          if (value != null) {
                            settingsProvider.setCoverSize(value);
                          }
                        },
                      ),
                    ),
                  ],
                ),

                // 3. "Clear local cache" button
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Show a confirmation dialog before clearing
                    _showClearCacheDialog(context, settingsProvider);
                  },
                  child: Text('Clear Local Cache'),
                ),

                // 4. "About" link
                SizedBox(height: 24),
                TextButton(
                  onPressed: () {
                    // This should open a web browser to the Open Library docs
                    // You'll need to use a package like 'url_launcher' for this.
                    // launch('https://openlibrary.org/developers/api');
                  },
                  child: Text('About Open Library API'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Helper method to show the confirmation dialog
  void _showClearCacheDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Cache'),
        content: Text('Are you sure you want to clear the local cache?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              settingsProvider.clearCache();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Cache cleared successfully!')),
              );
            },
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }
}