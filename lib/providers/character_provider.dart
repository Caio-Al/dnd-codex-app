import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/character_sheet.dart';
import '../services/local_storage_service.dart';

class CharacterProvider extends ChangeNotifier {
  final List<CharacterSheet> _characters = [];

  List<CharacterSheet> get characters => List.unmodifiable(_characters);

  Future<void> loadCharacters() async {
    final raw = await LocalStorageService.readStringList('characters');
    _characters
      ..clear()
      ..addAll(raw.map((e) => CharacterSheet.fromJson(jsonDecode(e))));
    notifyListeners();
  }

  Future<void> addCharacter(CharacterSheet character) async {
    _characters.add(character);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteCharacter(String id) async {
    _characters.removeWhere((c) => c.id == id);
    await _persist();
    notifyListeners();
  }

  CharacterSheet? findById(String id) {
    try {
      return _characters.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _persist() async {
    final encoded = _characters.map((e) => jsonEncode(e.toJson())).toList();
    await LocalStorageService.saveStringList('characters', encoded);
  }
}
