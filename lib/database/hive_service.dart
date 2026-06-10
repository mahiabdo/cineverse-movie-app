import 'dart:convert';
import 'package:hive/hive.dart';
import '../models/movie.dart';

class HiveService {
  final String _boxName = 'moviesBox';

  Future<void> saveDownloadedMovie(Movie movie) async {
    final box = Hive.box(_boxName);
    // Use movie id as key
    await box.put(movie.id.toString(), json.encode(movie.toJson()));
  }

  Future<void> removeDownloadedMovie(int movieId) async {
    final box = Hive.box(_boxName);
    await box.delete(movieId.toString());
  }

  List<Movie> getDownloadedMovies() {
    final box = Hive.box(_boxName);
    List<Movie> movies = [];
    for (var key in box.keys) {
      final String? jsonStr = box.get(key);
      if (jsonStr != null) {
        movies.add(Movie.fromJson(json.decode(jsonStr)));
      }
    }
    return movies;
  }

  bool isDownloaded(int movieId) {
    final box = Hive.box(_boxName);
    return box.containsKey(movieId.toString());
  }
}
