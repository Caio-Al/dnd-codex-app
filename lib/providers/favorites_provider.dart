import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/favorite_item.dart';
import '../services/local_storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<FavoriteItem> _favorites = [];

  List<FavoriteItem> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String id) {
    return _favorites.any((item) => item.id == id);
  }

  Future<void> loadFavorites() async {
    final raw = await LocalStorageService.readStringList('favorites');
    _favorites
      ..clear()
      ..addAll(raw.map((e) => FavoriteItem.fromJson(jsonDecode(e))));
    notifyListeners();
  }

  Future<void> toggleFavorite(FavoriteItem item) async {
    final index = _favorites.indexWhere((e) => e.id == item.id);

    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(item);
    }

    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final encoded = _favorites.map((e) => jsonEncode(e.toJson())).toList();
    await LocalStorageService.saveStringList('favorites', encoded);
  }
}
