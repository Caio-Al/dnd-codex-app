import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_item.dart';
import '../providers/favorites_provider.dart';
import '../services/dnd_api_service.dart';

class SpellDetailScreen extends StatelessWidget {
  const SpellDetailScreen({super.key});

  String? _extractIndex(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is String) return args;
    if (args is Map && args['index'] != null) {
      return args['index'].toString();
    }
    return null;
  }

  String? _extractName(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map && args['name'] != null) {
      return args['name'].toString();
    }
    return null;
  }

  Widget _infoTile(String label, String value) {
    return Card(child: ListTile(title: Text(label), subtitle: Text(value)));
  }

  Widget _textSection(String title, List<String> texts) {
    if (texts.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...texts.map(
              (text) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final index = _extractIndex(context);
    final initialName = _extractName(context);

    if (index == null || index.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Magia')),
        body: const Center(child: Text('Magia não informada.')),
      );
    }

    final service = DndApiService();

    return FutureBuilder<Map<String, dynamic>>(
      future: service.getSpellDetail(index),
      builder: (context, snapshot) {
        final appBarTitle =
            snapshot.data?['name']?.toString() ?? initialName ?? 'Magia';

        return Scaffold(
          appBar: AppBar(title: Text(appBarTitle)),
          body:
              snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.hasError
                  ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('Erro ao carregar magia:\n${snapshot.error}'),
                    ),
                  )
                  : _buildBody(context, snapshot.data ?? {}, index),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    Map<String, dynamic> data,
    String index,
  ) {
    final name = (data['name'] ?? 'Magia').toString();
    final level = (data['level'] ?? '-').toString();
    final school = (data['school']?['name'] ?? '-').toString();
    final range = (data['range'] ?? '-').toString();
    final duration = (data['duration'] ?? '-').toString();
    final castingTime = (data['casting_time'] ?? '-').toString();
    final attackType = (data['attack_type'] ?? '-').toString();
    final components =
        (data['components'] is List)
            ? (data['components'] as List).map((e) => e.toString()).join(', ')
            : '-';

    final desc =
        (data['desc'] is List)
            ? (data['desc'] as List).map((e) => e.toString()).toList()
            : <String>[];

    final higherLevel =
        (data['higher_level'] is List)
            ? (data['higher_level'] as List).map((e) => e.toString()).toList()
            : <String>[];

    return Consumer<FavoritesProvider>(
      builder: (context, favorites, child) {
        final favorite = FavoriteItem(
          id: 'spell:$index',
          type: 'Spell',
          index: index,
          name: name,
        );
        final isFav = favorites.isFavorite(favorite.id);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      child: Icon(Icons.auto_fix_high),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await favorites.toggleFavorite(favorite);
                      },
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _infoTile('Nível', level),
            _infoTile('Escola', school),
            _infoTile('Alcance', range),
            _infoTile('Duração', duration),
            _infoTile('Tempo de conjuração', castingTime),
            _infoTile('Tipo de ataque', attackType),
            _infoTile('Componentes', components),
            _textSection('Descrição', desc),
            _textSection('Em níveis superiores', higherLevel),
          ],
        );
      },
    );
  }
}
