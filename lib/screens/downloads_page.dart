import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/movie_card.dart';
import '../utils/constants.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.primaryColor,
      appBar: AppBar(
        title: const Text('Offline Downloads'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.downloadedMovies.isEmpty) {
            return const Center(
              child: Text(
                'No movies downloaded for offline viewing.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
            ),
            itemCount: provider.downloadedMovies.length,
            itemBuilder: (context, index) {
              return MovieCard(movie: provider.downloadedMovies[index], isHeroEnabled: false);
            },
          );
        },
      ),
    );
  }
}
