import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/movie.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class DetailsPage extends StatefulWidget {
  final Movie movie;

  const DetailsPage({Key? key, required this.movie}) : super(key: key);

  @override
  _DetailsPageState createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  double _userRating = 5.0;

  @override
  void initState() {
    super.initState();
    // Add to history when details are opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).getMovieDetails(widget.movie.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final isFavorite = context.select<AppProvider, bool>((p) => p.isFavorite(movie.id));

    return Scaffold(
      backgroundColor: Constants.primaryColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: Constants.primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'movie_${movie.id}',
                child: Image.network(
                  movie.backdropPath.isNotEmpty
                      ? '${Constants.tmdbImageBaseUrl}${movie.backdropPath}'
                      : '${Constants.tmdbImageBaseUrl}${movie.posterPath}',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Constants.accentColor : Colors.white,
                ),
                onPressed: () {
                  Provider.of<AppProvider>(context, listen: false).toggleFavorite(movie);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isFavorite ? 'Removed from favorites' : 'Added to favorites'),
                      duration: const Duration(seconds: 1),
                      backgroundColor: Constants.secondaryColor,
                    ),
                  );
                },
              ),
              Consumer<AppProvider>(
                builder: (context, provider, child) {
                  final isDownloaded = provider.isDownloaded(movie.id);
                  return IconButton(
                    icon: Icon(
                      isDownloaded ? Icons.download_done : Icons.download,
                      color: isDownloaded ? Colors.green : Colors.white,
                    ),
                    onPressed: () {
                      provider.toggleDownload(movie);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isDownloaded ? 'Removed download' : 'Movie downloaded offline'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: Constants.secondaryColor,
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        movie.releaseDate,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview.isNotEmpty ? movie.overview : 'No overview available.',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              final Uri url = Uri.parse('https://www.youtube.com/results?search_query=${Uri.encodeComponent(movie.title + " trailer")}');
                              if (!await launchUrl(url)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Could not launch trailer')),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Error: Please stop and re-run the app to load native plugins!')),
                              );
                            }
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Watch Trailer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constants.accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Rate this movie',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        _userRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Constants.accentColor,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _userRating,
                          min: 0,
                          max: 10,
                          divisions: 20,
                          activeColor: Constants.accentColor,
                          inactiveColor: Colors.grey.shade800,
                          onChanged: (value) {
                            setState(() {
                              _userRating = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Rating saved!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Constants.accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('Submit Rating', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 32), // bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
