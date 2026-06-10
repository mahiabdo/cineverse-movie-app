import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';
import '../models/user.dart';

/// A simulated 'Freebase' (or Firebase) service that performs CRUD operations
/// locally using SharedPreferences. This acts as our database.
class FreebaseService {
  static const String _favoritesKey = 'freebase_favorites';
  static const String _profileKey = 'freebase_profile';
  static const String _historyKey = 'freebase_history';

  // --- Favorites CRUD ---

  Future<void> saveFavorite(Movie movie) async {
    final prefs = await SharedPreferences.getInstance();
    List<Movie> favorites = await getFavorites();
    
    // Avoid duplicates
    if (!favorites.any((m) => m.id == movie.id)) {
      favorites.add(movie);
      final String encodedData = json.encode(favorites.map((m) => m.toJson()).toList());
      await prefs.setString(_favoritesKey, encodedData);
    }
  }

  Future<void> removeFavorite(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    List<Movie> favorites = await getFavorites();
    
    favorites.removeWhere((m) => m.id == movieId);
    final String encodedData = json.encode(favorites.map((m) => m.toJson()).toList());
    await prefs.setString(_favoritesKey, encodedData);
  }

  Future<List<Movie>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_favoritesKey);
    
    if (data != null) {
      final List<dynamic> decodedData = json.decode(data);
      return decodedData.map((json) => Movie.fromJson(json)).toList();
    }
    return [];
  }

  Future<bool> isFavorite(int movieId) async {
    List<Movie> favorites = await getFavorites();
    return favorites.any((m) => m.id == movieId);
  }

  // --- User Profile CRUD ---

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = json.encode(profile.toJson());
    await prefs.setString(_profileKey, encodedData);
  }

  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_profileKey);
    
    if (data != null) {
      return UserProfile.fromJson(json.decode(data));
    }
    return null;
  }

  // --- Viewing History CRUD ---
  
  Future<void> addToHistory(Movie movie) async {
    final prefs = await SharedPreferences.getInstance();
    List<Movie> history = await getHistory();
    
    // Remove if exists to move it to the top
    history.removeWhere((m) => m.id == movie.id);
    history.insert(0, movie); // Add to beginning
    
    // Keep only last 20
    if (history.length > 20) {
      history = history.sublist(0, 20);
    }
    
    final String encodedData = json.encode(history.map((m) => m.toJson()).toList());
    await prefs.setString(_historyKey, encodedData);
  }

  Future<List<Movie>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_historyKey);
    
    if (data != null) {
      final List<dynamic> decodedData = json.decode(data);
      return decodedData.map((json) => Movie.fromJson(json)).toList();
    }
    return [];
  }
}
