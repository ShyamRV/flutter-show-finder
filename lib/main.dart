import 'package:flutter/material.dart';

import 'screens/search_shows_screen.dart';
import 'services/favorites_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _favorites = FavoritesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Show Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
        useMaterial3: true,
      ),
      home: SearchShowsScreen(favorites: _favorites),
    );
  }
}
