import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../utils/constants.dart';

class ApiService {
  // Fetch popular movies
  Future<List<Movie>> getPopularMovies() async {
    // Return mock data if API key is not set to prevent UI error
    if (Constants.tmdbApiKey == 'YOUR_TMDB_API_KEY') {
      await Future.delayed(const Duration(seconds: 1)); // Simulate network
      return _getMockMovies();
    }

    try {
      final response = await http.get(_tmdbUri('/movie/popular'));

      if (response.statusCode == 200) {
        return _parseMovieList(response.body);
      } else {
        throw Exception(
          'Failed to load popular movies (Status: ${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Error fetching popular movies: $e');
    }
  }

  // Fetch movie by ID
  Future<Movie> getMovieById(int movieId) async {
    if (Constants.tmdbApiKey == 'YOUR_TMDB_API_KEY') {
      await Future.delayed(const Duration(milliseconds: 500));
      return _getMockMovies().firstWhere(
        (m) => m.id == movieId,
        orElse: () => _getMockMovies()[0],
      );
    }

    try {
      final response = await http.get(_tmdbUri('/movie/$movieId'));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Invalid movie details response');
        }
        return Movie.fromJson(decoded);
      } else {
        throw Exception('Failed to load movie details');
      }
    } catch (e) {
      throw Exception('Error fetching movie details: $e');
    }
  }

  // Search movies
  Future<List<Movie>> searchMovies(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return [];
    }

    if (Constants.tmdbApiKey == 'YOUR_TMDB_API_KEY') {
      await Future.delayed(const Duration(seconds: 1));
      return _getMockMovies()
          .where(
            (m) => m.title.toLowerCase().contains(trimmedQuery.toLowerCase()),
          )
          .toList();
    }

    try {
      final response = await http.get(
        _tmdbUri('/search/movie', {
          'query': trimmedQuery,
          'include_adult': 'false',
        }),
      );

      if (response.statusCode == 200) {
        return _parseMovieList(response.body);
      } else {
        throw Exception(
          'Failed to search movies (Status: ${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Error searching movies: $e');
    }
  }

  Uri _tmdbUri(String path, [Map<String, String>? queryParameters]) {
    final baseUri = Uri.parse(Constants.tmdbBaseUrl);
    final normalizedPath = '${baseUri.path}$path';

    return baseUri.replace(
      path: normalizedPath,
      queryParameters: {'api_key': Constants.tmdbApiKey, ...?queryParameters},
    );
  }

  List<Movie> _parseMovieList(String responseBody) {
    final decoded = json.decode(responseBody);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid movie list response');
    }

    final results = decoded['results'];
    if (results is! List) {
      return [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(Movie.fromJson)
        .where((movie) => movie.id != 0 && movie.posterPath.isNotEmpty)
        .toList();
  }

  // Mock Data Helper
  List<Movie> _getMockMovies() {
    return [
      Movie(
        id: 1,
        title: 'Inception',
        overview:
            'A thief who steals corporate secrets through the use of dream-sharing technology.',
        posterPath: '/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg',
        backdropPath: '/s3TBrRGB1invsyVmLjvcb8tP4P3.jpg',
        voteAverage: 8.8,
        releaseDate: '2010-07-16',
      ),
      Movie(
        id: 2,
        title: 'Interstellar',
        overview:
            'A team of explorers travel through a wormhole in space in an attempt to ensure humanity\'s survival.',
        posterPath: '/gEU2QlsUUHXjNpeVDcbGkR8R82Z.jpg',
        backdropPath: '/xJHokMbljvjEVAJS8wZZDPEQ817.jpg',
        voteAverage: 8.6,
        releaseDate: '2014-11-07',
      ),
      Movie(
        id: 3,
        title: 'The Dark Knight',
        overview:
            'Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice.',
        posterPath: '/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
        backdropPath: '/hqkIcbrOHL86UncnHCGcfaQEXf3.jpg',
        voteAverage: 9.0,
        releaseDate: '2008-07-18',
      ),
      Movie(
        id: 4,
        title: 'Dune: Part Two',
        overview:
            'Paul Atreides unites with Chani and the Fremen while on a warpath of revenge.',
        posterPath: '/1pdfLvkbY9ohJlCjQH2IGpbRXYS.jpg',
        backdropPath: '/8rpDcsfLJypbO6vtec02sW2NqtO.jpg',
        voteAverage: 8.8,
        releaseDate: '2024-03-01',
      ),
      Movie(
        id: 5,
        title: 'Avatar: The Way of Water',
        overview:
            'Jake Sully lives with his newfound family formed on the extrasolar moon Pandora.',
        posterPath: '/t6HIqrHezINNdIyjEEdzihGvE0X.jpg',
        backdropPath: '/1qOQkU0hS0hW1KntjFz3035Z9I0.jpg',
        voteAverage: 7.6,
        releaseDate: '2022-12-16',
      ),
      Movie(
        id: 6,
        title: 'Avengers: Endgame',
        overview:
            'The Avengers assemble once more in order to reverse Thanos\' actions.',
        posterPath: '/or06FN3Dka5tukK1e9sl16pB3iy.jpg',
        backdropPath: '/7RyHsO4yDXtBv1zUU3mTpHeQ0d5.jpg',
        voteAverage: 8.4,
        releaseDate: '2019-04-26',
      ),
      Movie(
        id: 7,
        title: 'The Matrix',
        overview:
            'A computer hacker learns from mysterious rebels about the true nature of his reality.',
        posterPath: '/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg',
        backdropPath: '/l4SAZXEhtzTwaB2QjN9D5XGkH80.jpg',
        voteAverage: 8.7,
        releaseDate: '1999-03-31',
      ),
      Movie(
        id: 8,
        title: 'Spider-Man: Across the Spider-Verse',
        overview:
            'Miles Morales catapults across the Multiverse, where he encounters a team of Spider-People.',
        posterPath: '/8Vt6mWEReuy4Of61Lnj5Xj704m8.jpg',
        backdropPath: '/4HodYYKEIsGOdinkGi2Ucz6X9i0.jpg',
        voteAverage: 8.4,
        releaseDate: '2023-05-31',
      ),
      Movie(
        id: 9,
        title: 'Fight Club',
        overview:
            'An insomniac office worker and a devil-may-care soap maker form an underground fight club.',
        posterPath: '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
        backdropPath: '/rr7E0NoGKxvbkb89eR1GwfoYjpA.jpg',
        voteAverage: 8.8,
        releaseDate: '1999-10-15',
      ),
      Movie(
        id: 10,
        title: 'The Godfather',
        overview:
            'The aging patriarch of an organized crime dynasty transfers control of his clandestine empire to his reluctant son.',
        posterPath: '/3bhkrj58Vtu7enYsRolD1fZdja1.jpg',
        backdropPath: '/tmU7GeKVybMWFButWEGl2M4GeiP.jpg',
        voteAverage: 9.2,
        releaseDate: '1972-03-14',
      ),
      Movie(
        id: 11,
        title: 'Oppenheimer',
        overview:
            'The story of J. Robert Oppenheimer\'s role in the development of the atomic bomb.',
        posterPath: '/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
        backdropPath: '/cceAsrZgX4a2Qk6gU3mQ5hB7vX7.jpg',
        voteAverage: 8.1,
        releaseDate: '2023-07-19',
      ),
      Movie(
        id: 12,
        title: 'Titanic',
        overview:
            'A seventeen-year-old aristocrat falls in love with a kind but poor artist aboard the luxurious, ill-fated R.M.S. Titanic.',
        posterPath: '/9xjZS2rlVxm8SFx8kPC3aIGCOYQ.jpg',
        backdropPath: '/vOiceILjjzGIGyE2mB6h5P4p7lM.jpg',
        voteAverage: 7.9,
        releaseDate: '1997-11-18',
      ),
      Movie(
        id: 13,
        title: 'Gladiator',
        overview:
            'A former Roman General sets out to exact vengeance against the corrupt emperor who murdered his family.',
        posterPath: '/ty8TGRuvJLPUmAR1H1nRIsgwvim.jpg',
        backdropPath: '/A22P7T41XJ1RIfwD5qM1vNto8B6.jpg',
        voteAverage: 8.5,
        releaseDate: '2000-05-04',
      ),
      Movie(
        id: 14,
        title: 'The Shawshank Redemption',
        overview:
            'Two imprisoned men bond over a number of years, finding solace and eventual redemption through acts of common decency.',
        posterPath: '/9cqNxxWXNDNVYp45AW8oIu9fL54.jpg',
        backdropPath: '/kXfqcdQKsToO0OUXHcrrNCHDBzO.jpg',
        voteAverage: 9.3,
        releaseDate: '1994-09-23',
      ),
      Movie(
        id: 15,
        title: 'Parasite',
        overview:
            'All unemployed, Ki-taek\'s family takes peculiar interest in the wealthy and glamorous Parks for their livelihood until they get entangled in an unexpected incident.',
        posterPath: '/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg',
        backdropPath: '/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg',
        voteAverage: 8.5,
        releaseDate: '2019-05-30',
      ),
      Movie(
        id: 16,
        title: 'Joker',
        overview:
            'During the 1980s, a failed stand-up comedian is driven insane and turns to a life of crime and chaos in Gotham City.',
        posterPath: '/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg',
        backdropPath: '/n6bUvigpRFqSwmPp1m2YADvdDcg.jpg',
        voteAverage: 8.2,
        releaseDate: '2019-10-02',
      ),
      Movie(
        id: 17,
        title: 'The Lord of the Rings: The Return of the King',
        overview:
            'Gandalf and Aragorn lead the World of Men against Sauron\'s army to draw his gaze from Frodo and Sam as they approach Mount Doom with the One Ring.',
        posterPath: '/rCzpDGLbOoPwLjy3OAm5NUPOTrC.jpg',
        backdropPath: '/lXhgNSYw2ALIWJY111wOOUuYQW8.jpg',
        voteAverage: 8.5,
        releaseDate: '2003-12-01',
      ),
      Movie(
        id: 18,
        title: 'John Wick: Chapter 4',
        overview:
            'With the price on his head ever increasing, John Wick uncovers a path to defeating The High Table.',
        posterPath: '/vZloFAK7NmvMGKE7VkF5UHaz0I.jpg',
        backdropPath: '/7I6VUdPj6tQECNHdviJkUHD2u89.jpg',
        voteAverage: 7.7,
        releaseDate: '2023-03-22',
      ),
      Movie(
        id: 19,
        title: 'Top Gun: Maverick',
        overview:
            'After thirty years, Maverick is still pushing the envelope as a top naval aviator, but must confront ghosts of his past when he leads TOP GUN\'s elite graduates on a mission.',
        posterPath: '/62HCnUTziyWcpDaBO2i1DX17ljH.jpg',
        backdropPath: '/AaV1YIdWKnjAIAOe8UUKBFm327v.jpg',
        voteAverage: 8.3,
        releaseDate: '2022-05-24',
      ),
      Movie(
        id: 20,
        title: 'Pulp Fiction',
        overview:
            'The lives of two mob hitmen, a boxer, a gangster and his wife, and a pair of diner bandits intertwine in four tales of violence and redemption.',
        posterPath: '/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg',
        backdropPath: '/suaEOtk1N1sgg2MTM7oZd2cfVp3.jpg',
        voteAverage: 8.9,
        releaseDate: '1994-09-10',
      ),
      Movie(
        id: 21,
        title: 'Mad Max: Fury Road',
        overview:
            'In a post-apocalyptic wasteland, a woman rebels against a tyrannical ruler in search for her homeland with the aid of a group of female prisoners, a psychotic worshiper, and a drifter named Max.',
        posterPath: '/hA2ple9q4cbBUGfA3oRo9Xq1d1L.jpg',
        backdropPath: '/t9nyF3r0WAlJ7KrJcJXU8VigO0.jpg',
        voteAverage: 8.1,
        releaseDate: '2015-05-13',
      ),
      Movie(
        id: 22,
        title: 'Goodfellas',
        overview:
            'The story of Henry Hill and his life in the mob, covering his relationship with his wife Karen Hill and his mob partners Jimmy Conway and Tommy DeVito.',
        posterPath: '/aKuFiU82s5ISJpGZp7YkIr3kCUd.jpg',
        backdropPath: '/sw7mordbZxgITU877yTpZCud90M.jpg',
        voteAverage: 8.7,
        releaseDate: '1990-09-12',
      ),
      Movie(
        id: 23,
        title: 'Se7en',
        overview:
            'Two detectives, a rookie and a veteran, hunt a serial killer who uses the seven deadly sins as his motives.',
        posterPath: '/6yoghtyTpznpAsCUzWHicU0OWRV.jpg',
        backdropPath: '/1v5Z0FaYqWIWvnMckDk9GZBLD6a.jpg',
        voteAverage: 8.6,
        releaseDate: '1995-09-22',
      ),
      Movie(
        id: 24,
        title: 'Forrest Gump',
        overview:
            'The presidencies of Kennedy and Johnson, the Vietnam War, the Watergate scandal and other historical events unfold from the perspective of an Alabama man with an IQ of 75, whose only desire is to be reunited with his childhood sweetheart.',
        posterPath: '/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg',
        backdropPath: '/qdIMHd4sEfJSckfVJfKQvisL02a.jpg',
        voteAverage: 8.8,
        releaseDate: '1994-06-23',
      ),
      Movie(
        id: 25,
        title: 'Star Wars: Episode V - The Empire Strikes Back',
        overview:
            'After the Rebels are brutally overpowered by the Empire on the ice planet Hoth, Luke Skywalker begins Jedi training with Yoda, while his friends are pursued across the galaxy by Darth Vader and bounty hunter Boba Fett.',
        posterPath: '/2l05cFWJ4qThD4qgXn3Xh3y63vE.jpg',
        backdropPath: '/5s9hHj57lK6GZlW5k5z2aH7A1R0.jpg',
        voteAverage: 8.7,
        releaseDate: '1980-05-20',
      ),
    ].where((m) => m.posterPath.isNotEmpty).toList();
  }
}
