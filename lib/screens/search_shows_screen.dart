import 'package:flutter/material.dart';

import '../models/tv_show.dart';
import '../services/favorites_store.dart';
import '../services/tvmaze_api.dart';
import 'show_detail_screen.dart';

class SearchShowsScreen extends StatefulWidget {
  const SearchShowsScreen({super.key, required this.favorites});

  final FavoritesStore favorites;

  @override
  State<SearchShowsScreen> createState() => _SearchShowsScreenState();
}

class _SearchShowsScreenState extends State<SearchShowsScreen> {
  final _api = TvMazeApi();
  final _controller = TextEditingController();
  List<TvShow> _results = [];
  bool _loading = false;
  String? _error;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    widget.favorites.load();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await _api.search(query);
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Search failed. Try again.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(TvShow show) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShowDetailScreen(show: show, favorites: widget.favorites, api: _api),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Show Finder')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search TV shows',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
              ),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null) Padding(
            padding: const EdgeInsets.all(8),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
          Expanded(
            child: _tab == 0
                ? _ShowList(shows: _results, onTap: _open)
                : ListenableBuilder(
                    listenable: widget.favorites,
                    builder: (context, _) => _ShowList(
                      shows: widget.favorites.items,
                      onTap: _open,
                      emptyText: 'No favorites yet.',
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), label: 'Favorites'),
        ],
      ),
    );
  }
}

class _ShowList extends StatelessWidget {
  const _ShowList({required this.shows, required this.onTap, this.emptyText = 'No shows found.'});

  final List<TvShow> shows;
  final ValueChanged<TvShow> onTap;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (shows.isEmpty) return Center(child: Text(emptyText));
    return ListView.builder(
      itemCount: shows.length,
      itemBuilder: (context, index) {
        final show = shows[index];
        return ListTile(
          leading: show.image == null
              ? const Icon(Icons.tv)
              : Image.network(show.image!, width: 48, fit: BoxFit.cover),
          title: Text(show.name),
          subtitle: Text(show.genres.join(', ')),
          trailing: show.rating == null ? null : Text('${show.rating}'),
          onTap: () => onTap(show),
        );
      },
    );
  }
}
