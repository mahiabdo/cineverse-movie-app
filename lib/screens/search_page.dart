import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/movie_card.dart';
import '../utils/constants.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _currentQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    final trimmedQuery = query.trim();
    final provider = Provider.of<AppProvider>(context, listen: false);

    if (trimmedQuery.isEmpty) {
      provider.clearSearch();
      return;
    }

    provider.searchMovies(trimmedQuery);
  }

  void _onSearch(String query) {
    _debounce?.cancel();
    final trimmedQuery = query.trim();

    if (mounted && _currentQuery != trimmedQuery) {
      setState(() {
        _currentQuery = trimmedQuery;
      });
    }

    _performSearch(trimmedQuery);
  }

  void _onSearchChanged(String query) {
    final trimmedQuery = query.trim();

    if (mounted && _currentQuery != trimmedQuery) {
      setState(() {
        _currentQuery = trimmedQuery;
      });
    }

    _debounce?.cancel();
    if (trimmedQuery.isEmpty) {
      Provider.of<AppProvider>(context, listen: false).clearSearch();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      Provider.of<AppProvider>(
        context,
        listen: false,
      ).searchMovies(trimmedQuery);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    if (mounted) {
      setState(() {
        _currentQuery = '';
      });
    }
    Provider.of<AppProvider>(context, listen: false).clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.primaryColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search for a movie...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _currentQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: _clearSearch,
                            ),
                      filled: true,
                      fillColor: Constants.secondaryColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: _onSearchChanged,
                    onSubmitted: _onSearch,
                    textInputAction: TextInputAction.search,
                  ),
                  const SizedBox(height: 16),
                  Consumer<AppProvider>(
                    builder: (context, provider, child) {
                      return Row(
                        children: [
                          const Icon(Icons.filter_list, color: Colors.grey),
                          const SizedBox(width: 8),
                          const Text(
                            'Min Rating: ',
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            provider.minRatingFilter.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Constants.accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: provider.minRatingFilter,
                              min: 0,
                              max: 10,
                              divisions: 20,
                              activeColor: Constants.accentColor,
                              inactiveColor: Colors.grey.shade800,
                              onChanged: (val) {
                                provider.setMinRatingFilter(val);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  final movies = provider.searchDisplayMovies;
                  final hasTypedQuery = _currentQuery.isNotEmpty;
                  final isSearching = provider.isSearchLoading && hasTypedQuery;
                  final errorMessage = provider.searchErrorMessage;

                  if (isSearching || (provider.isLoading && movies.isEmpty)) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Constants.accentColor,
                      ),
                    );
                  }

                  if (errorMessage != null && hasTypedQuery) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Constants.accentColor,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              errorMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _onSearch(_currentQuery),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Constants.accentColor,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (provider.errorMessage != null &&
                      !hasTypedQuery &&
                      movies.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Constants.accentColor,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              provider.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => provider.fetchPopularMovies(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Constants.accentColor,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (movies.isEmpty && hasTypedQuery) {
                    return const Center(
                      child: Text(
                        'No movies found.',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  } else if (movies.isEmpty) {
                    return const Center(
                      child: Text(
                        'No movies available.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                        ),
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      return MovieCard(movie: movies[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
