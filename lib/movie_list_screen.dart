import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kino/services/tmdb_service.dart';

// --- ЕКРАН 1: СПИСОК ФІЛЬМІВ ЗА ЖАНРОМ ---
class MovieListScreen extends StatefulWidget {
  final int genreId;
  final String title;

  const MovieListScreen({
    super.key,
    required this.genreId,
    required this.title,
  });

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final TMDBService _tmdbService = TMDBService();
  late Future<List<Map<String, dynamic>>> _moviesFuture;

  @override
  void initState() {
    super.initState();
    _moviesFuture = _tmdbService.fetchMoviesByGenre(widget.genreId);
  }

  void _navigateToMovieDetails(Map<String, dynamic> movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailScreen(movie: movie),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Топ 10: ${widget.title}'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _moviesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Помилка: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Фільми не знайдено.'));
          } else {
            final movies = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                final posterPath = movie['poster_path'];
                final movieTitle = movie['title'] as String;
                final imageUrl = posterPath != null
                    ? '${TMDBService.baseImageUrl}$posterPath'
                    : null;

                return InkWell(
                  onTap: () => _navigateToMovieDetails(movie),
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 120,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              bottomLeft: Radius.circular(12),
                            ),
                            child: imageUrl != null
                                ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) => const Icon(Icons.movie, size: 50),
                            )
                                : const Icon(Icons.movie_filter, size: 80, color: Colors.grey),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${index + 1}. $movieTitle',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text('Рейтинг: ${movie['vote_average']} ⭐',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Дата: ${movie['release_date']}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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


// --- ЕКРАН 2: ДЕТАЛІ ФІЛЬМУ ---
class MovieDetailScreen extends StatelessWidget {
  final Map<String, dynamic> movie;
  static final TMDBService _tmdbService = TMDBService();

  const MovieDetailScreen({super.key, required this.movie});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final posterPath = movie['poster_path'];
    final imageUrl = posterPath != null
        ? '${TMDBService.baseImageUrl}$posterPath'
        : null;
    final movieId = movie['id'] as int;

    return Scaffold(
      appBar: AppBar(
        title: Text(movie['title']),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: SizedBox(
                height: 300,
                child: imageUrl != null
                    ? CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.movie_filter, size: 100),
                )
                    : const Icon(Icons.movie_filter, size: 100),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Опис',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Text(
              movie['overview'] ?? 'Опис відсутній.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Рейтинг: ${movie['vote_average']} ⭐', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text('Дата виходу: ${movie['release_date']}', style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 30),

            Text(
              'Посилання на платформи та інформацію',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),

            FutureBuilder<List<String>>(
              future: _tmdbService.fetchExternalLinks(movieId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ));
                } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  return Column(
                    children: snapshot.data!.map((link) {
                      String platformName = link.contains('imdb.com') ? 'IMDb' : 'TMDB (Інфо)';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: ElevatedButton.icon(
                          onPressed: () => _launchUrl(link),
                          icon: link.contains('imdb.com') ? const Icon(Icons.public) : const Icon(Icons.info_outline),
                          label: Text('Відкрити на $platformName'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 40),
                            backgroundColor: Theme.of(context).colorScheme.secondary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                } else {
                  return const Text('Зовнішні посилання не знайдено.');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}