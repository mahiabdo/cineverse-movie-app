# CineVerse (Movie App)

A full-featured, professional, and scalable Flutter application designed with a beautiful user interface and smooth UX. CineVerse allows users to browse popular movies, search for movies, view details, manage favorites, and maintain a user profile.

## Features Included

- **Home Page**: Displays popular movies using a responsive GridView.
- **Search Page**: Search for any movie with a smooth integration with the TMDB API.
- **Favorites**: Save and remove movies to/from favorites locally.
- **Profile**: Update user profile with forms and validation.
- **Details Page**: View movie details, poster, overview, and give a rating.
- **Database (Mocked Freebase)**: Data persistence for favorites, history, and user profiles using `shared_preferences` as a mock for NoSQL document stores like Freebase/Firebase.
- **API Integration**: Connects to the TMDB API to fetch popular and searched movies.
- **Smooth UX**: Navigator 2.0 style navigation, Hero animations, dynamic states.

## Architecture & Project Structure

The project follows a modular Architecture ensuring clean code, reusability, and extendability.

```
lib/
├── main.dart             # Entry point, theme configuration, and Provider initialization
├── models/               # Data classes (POJO) with JSON parsing (Movie, UserProfile)
├── providers/            # State Management using Provider (AppProvider)
├── screens/              # UI Views (HomePage, SearchPage, DetailsPage, etc.)
├── services/             # Business Logic and External APIs (ApiService, FreebaseService)
├── utils/                # Constants, colors, typography, theme configs
└── widgets/              # Reusable components (MovieCard)
```

## Setup Instructions

### 1. API Setup (TMDB)
The application relies on The Movie Database (TMDB) API. 
1. Create an account at [TMDB](https://www.themoviedb.org/).
2. Go to Settings > API and generate an API key.
3. Open `lib/utils/constants.dart`.
4. Replace `YOUR_TMDB_API_KEY` with your actual API key:
   ```dart
   static const String tmdbApiKey = 'your_actual_api_key_here';
   ```

### 2. Database Setup (Mocked Freebase)
This app simulates Freebase (a document-oriented DB) CRUD behavior through the `FreebaseService` located in `lib/services/freebase_service.dart`. We use `shared_preferences` for quick localized caching representing real network database calls. For a real production scale, you can substitute the implementation within `FreebaseService` to point to Firebase Firestore or Supabase without changing any UI code.

### 3. How to Run the App
1. Ensure you have Flutter installed and set up.
2. Clone or open the repository in your IDE (VS Code / Android Studio).
3. Run `flutter pub get` to install dependencies.
4. Run `flutter run` or press F5 in VS Code to launch the app on an emulator or physical device.

## State Management
We use the `provider` package to handle the application state globally. The `AppProvider` handles caching data and notifying UI listeners immediately, ensuring a reactive UI design.

## UI/UX Details
- **Google Fonts**: Uses 'Poppins' for a premium look.
- **Cached Network Images**: Used for optimized fetching of movie posters.
- **Hero Animations**: Seamless transitions between Movie Cards and Details Page.
- **Dark Theme**: Eye-friendly, cinematic dark design customized via colors in `constants.dart`.

## Extendability
The code is built to be easily extendable. If you want to add Firebase Auth, you can replace the logic in `profile_page.dart` and `freebase_service.dart`. State variables in `AppProvider` can be easily scaled for caching features like watchlists and recommendations.
