import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tv_show.dart';

class FavoritesStore extends ChangeNotifier {
  static const _key = 'favorite_shows';
  final Map<int, TvShow> _items = {};

  List<TvShow> get items => _items.values.toList();

  bool contains(int id) => _items.containsKey(id);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _items.clear();
    if (raw != null) {
      for (final item in jsonDecode(raw) as List<dynamic>) {
        final show = TvShow.fromJson(item as Map<String, dynamic>);
        _items[show.id] = show;
      }
    }
    notifyListeners();
  }

  Future<void> toggle(TvShow show) async {
    if (_items.containsKey(show.id)) {
      _items.remove(show.id);
    } else {
      _items[show.id] = show;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_items.values.map((s) => s.toJson()).toList()));
  }
}
