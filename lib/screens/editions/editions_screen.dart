// Import necessary packages and files
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookfinder/providers/editions_provider.dart';
import 'package:bookfinder/models/edition.dart';

class EditionsScreen extends StatefulWidget {
  final String workId;
  final String workTitle;

  const EditionsScreen({
    Key? key,
    required this.workId,
    required this.workTitle,
  }) : super(key: key);

  @override
  _EditionsScreenState createState() => _EditionsScreenState();
}

class _EditionsScreenState extends State<EditionsScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedLanguage;
  int? _selectedYear;

  @override
  void initState() {
    super.initState();
    final editionsProvider = Provider.of<EditionsProvider>(context, listen: false);
    editionsProvider.fetchEditions(widget.workId);

    // Add a listener for infinite scrolling
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      Provider.of<EditionsProvider>(context, listen: false).loadMoreEditions(widget.workId);
    }
  }

  // A helper method to filter the editions based on selected language and year
  List<Edition> _getFilteredEditions(List<Edition> allEditions) {
    return allEditions.where((edition) {
      final bool languageMatch = _selectedLanguage == null || edition.languages.contains(_selectedLanguage);
      final bool yearMatch = _selectedYear == null || edition.publishYear == _selectedYear;
      return languageMatch && yearMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All editions of ${widget.workTitle}'),
      ),
      body: Consumer<EditionsProvider>(
        builder: (context, editionsProvider, child) {
          // Display loading state
          if (editionsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // Display error state
          if (editionsProvider.errorMessage.isNotEmpty) {
            return Center(child: Text(editionsProvider.errorMessage));
          }

          // Build the main UI with filters and the list of editions
          final filteredEditions = _getFilteredEditions(editionsProvider.editions);

          return Column(
            children: [
              // Filter section
              _buildFilters(context, editionsProvider),

              // Edition list
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: filteredEditions.length + (editionsProvider.isFetchingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == filteredEditions.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final edition = filteredEditions[index];
                    return ListTile(
                      leading: edition.coverUrl != null
                          ? Image.network(edition.coverUrl!, fit: BoxFit.cover, width: 50)
                          : const SizedBox(width: 50, child: Icon(Icons.book)),
                      title: Text(edition.title),
                      subtitle: Text(
                        'Published: ${edition.publishYear ?? 'N/A'}\n'
                            'Languages: ${edition.languages.isNotEmpty ? edition.languages.join(', ') : 'N/A'}\n'
                            'Authors: ${edition.authors.join(', ')}',
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Helper method to build the filter dropdowns and slider
  Widget _buildFilters(BuildContext context, EditionsProvider editionsProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          // Language filter dropdown
          DropdownButton<String>(
            hint: const Text('Filter by Language'),
            value: _selectedLanguage,
            items: editionsProvider.allLanguages.map((lang) {
              return DropdownMenuItem<String>(
                value: lang,
                child: Text(lang),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedLanguage = newValue;
              });
            },
          ),
          const SizedBox(width: 16),
          // Year filter placeholder (could be a dropdown or slider)
          DropdownButton<int>(
            hint: const Text('Filter by Year'),
            value: _selectedYear,
            items: editionsProvider.allPublishYears.map((year) {
              return DropdownMenuItem<int>(
                value: year,
                child: Text(year.toString()),
              );
            }).toList(),
            onChanged: (int? newValue) {
              setState(() {
                _selectedYear = newValue;
              });
            },
          ),
        ],
      ),
    );
  }
}