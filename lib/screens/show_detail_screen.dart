import 'package:flutter/material.dart';

import '../models/tv_show.dart';
import '../services/favorites_store.dart';
import '../services/tvmaze_api.dart';

class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen({
    super.key,
    required this.show,
    required this.favorites,
    required this.api,
  });

  final TvShow show;
  final FavoritesStore favorites;
  final TvMazeApi api;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: api.details(show.id),
      builder: (context, snapshot) {
        final detail = snapshot.data ?? show;
        return Scaffold(
          appBar: AppBar(
            title: Text(detail.name),
            actions: [
              ListenableBuilder(
                listenable: favorites,
                builder: (context, _) {
                  final saved = favorites.contains(detail.id);
                  return IconButton(
                    icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                    onPressed: () => favorites.toggle(detail),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (detail.image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(detail.image!, height: 280, fit: BoxFit.cover),
                ),
              const SizedBox(height: 12),
              if (detail.rating != null)
                Text('Rating ${detail.rating} · ${detail.premiered ?? ''}'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [for (final genre in detail.genres) Chip(label: Text(genre))],
              ),
              const SizedBox(height: 12),
              if (snapshot.connectionState != ConnectionState.done)
                const LinearProgressIndicator(),
              Text(detail.summary.isEmpty ? 'No summary available.' : detail.summary),
            ],
          ),
        );
      },
    );
  }
}
