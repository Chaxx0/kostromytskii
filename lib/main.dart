import 'package:flutter/material.dart';
import 'package:kino/services/tmdb_service.dart';
import 'package:kino/movie_list_screen.dart';

void main() {
  runApp(const KinoApp());
}

class KinoApp extends StatelessWidget {
  const KinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kino Finder',
      // ОНОВЛЕНА ТЕМА
      theme: ThemeData(
        brightness: Brightness.dark, // Темна тема
        primarySwatch: Colors.blueGrey,
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueGrey, // Основний акцент
          secondary: Color(0xFFE50914), // Червоний акцент
          background: Color(0xFF141414), // Дуже темний фон
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF141414),
          elevation: 0,
        ),
        cardTheme: const CardTheme(
          color: Color(0xFF212121), // Трохи світліший фон для карток
        ),
      ),
      home: const GenreSelectionScreen(),
    );
  }
}
class GenreSelectionScreen extends StatefulWidget {
  const GenreSelectionScreen({super.key});
  @override
  State<GenreSelectionScreen> createState() => _GenreSelectionScreenState();
}
class _GenreSelectionScreenState extends State<GenreSelectionScreen> {
  final TMDBService _tmdbService = TMDBService();
  late Future<List<Map<String, dynamic>>> _genresFuture;
  @override
  void initState() {
    super.initState();
    _genresFuture = _tmdbService.fetchGenres();
  }
  void _navigateToMovieList(int genreId, String genreName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieListScreen(
          genreId: genreId,
          title: genreName,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Оберіть Жанр 🎬'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _genresFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Помилка завантаження: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Жанри не знайдено.'));
          } else {
            final genres = snapshot.data!;
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 3 / 1.5,
              ),
              itemCount: genres.length,
              itemBuilder: (context, index) {
                final genre = genres[index];
                final genreId = genre['id'] as int;
                final genreName = genre['name'] as String;

                return InkWell(
                  onTap: () => _navigateToMovieList(genreId, genreName),
                  child: Container( // Стилізований Container замість Card
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary.withOpacity(0.4),
                          Theme.of(context).colorScheme.background,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          genreName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}