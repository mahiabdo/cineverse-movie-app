import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/freebase_service.dart';
import '../database/hive_service.dart';

class AppProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FreebaseService _dbService = FreebaseService();
  final HiveService _hiveService = HiveService();

  List<Movie> _popularMovies = [];
  List<Movie> _searchResult = [];
  List<Movie> _favorites = [];
  List<Movie> _history = [];
  List<Movie> _downloadedMovies = [];
  UserProfile? _userProfile;

  bool _isLoading = false;
  bool _isSearchLoading = false;
  String? _errorMessage;
  String? _searchErrorMessage;
  String _searchQuery = '';
  int _searchRequestId = 0;
  double _minRatingFilter = 0.0;

  List<Movie> get popularMovies => _popularMovies;
  List<Movie> get searchResult =>
      _searchResult.where((m) => m.voteAverage >= _minRatingFilter).toList();
  List<Movie> get searchDisplayMovies {
    final source = _searchQuery.isEmpty ? _popularMovies : _searchResult;
    return source.where((m) => m.voteAverage >= _minRatingFilter).toList();
  }

  List<Movie> get favorites => _favorites;
  List<Movie> get history => _history;
  List<Movie> get downloadedMovies => _downloadedMovies;
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isSearchLoading => _isSearchLoading;
  String? get errorMessage => _errorMessage;
  String? get searchErrorMessage => _searchErrorMessage;
  String get searchQuery => _searchQuery;
  double get minRatingFilter => _minRatingFilter;

  AppProvider() {
    _initApp();
  }

  void setMinRatingFilter(double value) {
    _minRatingFilter = value;
    notifyListeners();
  }

  Future<void> _initApp() async {
    await fetchPopularMovies();
    await loadFavorites();
    await loadHistory();
    await loadUserProfile();
    loadDownloadedMovies();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchPopularMovies() async {
    _setLoading(true);
    _setError(null);
    try {
      _popularMovies = await _apiService.getPopularMovies();
    } catch (e) {
      _setError(e.toString());
    }
    _setLoading(false);
  }

  Future<void> searchMovies(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      clearSearch();
      return;
    }

    if (trimmedQuery == _searchQuery && _isSearchLoading) {
      return;
    }

    if (trimmedQuery == _searchQuery &&
        _searchResult.isNotEmpty &&
        _searchErrorMessage == null) {
      return;
    }

    final requestId = ++_searchRequestId;
    _searchQuery = trimmedQuery;
    _searchResult = [];
    _searchErrorMessage = null;
    _isSearchLoading = true;
    notifyListeners();

    try {
      final results = await _apiService.searchMovies(trimmedQuery);
      if (requestId != _searchRequestId) return;
      _searchResult = results;
    } catch (e) {
      if (requestId != _searchRequestId) return;
      _searchErrorMessage = e.toString();
      _searchResult = [];
    } finally {
      if (requestId == _searchRequestId) {
        _isSearchLoading = false;
        notifyListeners();
      }
    }
  }

  void clearSearch() {
    _searchRequestId++;
    if (_searchQuery.isEmpty &&
        _searchResult.isEmpty &&
        !_isSearchLoading &&
        _searchErrorMessage == null) {
      return;
    }

    _searchQuery = '';
    _searchResult = [];
    _searchErrorMessage = null;
    _isSearchLoading = false;
    notifyListeners();
  }

  Future<Movie?> getMovieDetails(int movieId) async {
    _setLoading(true);
    _setError(null);
    try {
      final movie = await _apiService.getMovieById(movieId);
      await _dbService.addToHistory(movie);
      await loadHistory();
      _setLoading(false);
      return movie;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return null;
    }
  }

  // Database actions
  Future<void> loadFavorites() async {
    _favorites = await _dbService.getFavorites();
    notifyListeners();
  }

  Future<void> toggleFavorite(Movie movie) async {
    bool isFav = await _dbService.isFavorite(movie.id);
    if (isFav) {
      await _dbService.removeFavorite(movie.id);
    } else {
      await _dbService.saveFavorite(movie);
    }
    await loadFavorites();
  }

  bool isFavorite(int movieId) {
    return _favorites.any((m) => m.id == movieId);
  }

  Future<void> loadHistory() async {
    _history = await _dbService.getHistory();
    notifyListeners();
  }

  Future<void> loadUserProfile() async {
    _userProfile = await _dbService.getUserProfile();
    notifyListeners();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _dbService.saveUserProfile(profile);
    await loadUserProfile();
  }

  // Download Actions (Hive)
  void loadDownloadedMovies() {
    _downloadedMovies = _hiveService.getDownloadedMovies();
    notifyListeners();
  }

  Future<void> toggleDownload(Movie movie) async {
    bool isDown = _hiveService.isDownloaded(movie.id);
    if (isDown) {
      await _hiveService.removeDownloadedMovie(movie.id);
    } else {
      await _hiveService.saveDownloadedMovie(movie);
    }
    loadDownloadedMovies();
  }

  bool isDownloaded(int movieId) {
    return _hiveService.isDownloaded(movieId);
  }
}
