import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tv_show.dart';

class TvMazeApi {
  static const _host = 'api.tvmaze.com';

  Future<List<TvShow>> search(String query) async {
    final response = await http.get(Uri.https(_host, '/search/shows', {'q': query}));
    if (response.statusCode != 200) {
      throw Exception('Search failed');
    }
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((item) => TvShow.fromSearch(item as Map<String, dynamic>)).toList();
  }

  Future<TvShow> details(int id) async {
    final response = await http.get(Uri.https(_host, '/shows/$id'));
    if (response.statusCode != 200) {
      throw Exception('Details failed');
    }
    return TvShow.fromShow(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
