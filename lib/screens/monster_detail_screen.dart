import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_item.dart';
import '../providers/favorites_provider.dart';
import '../services/dnd_api_service.dart';
import '../widgets/dnd_image_integration.dart';

class MonsterDetailScreen extends StatelessWidget {
  const MonsterDetailScreen({super.key});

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

  String _armorClassText(dynamic armorClass) {
    if (armorClass is int) return armorClass.toString();

    if (armorClass is List && armorClass.isNotEmpty) {
      final first = armorClass.first;
      if (first is Map<String, dynamic>) {
        final value = first['value']?.toString() ?? '-';
        final type = first['type']?.toString() ?? '';
        return type.isEmpty ? value : '$value ($type)';
      }
      return first.toString();
    }

    return '-';
  }

  String _mapToReadableText(dynamic value) {
    if (value is Map) {
      return value.entries.map((e) => '${e.key}: ${e.value}').join(' | ');
    }
    return '-';
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();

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
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('• $item'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _actionList(dynamic actions) {
    if (actions is List) {
      return actions.map((action) {
        if (action is Map<String, dynamic>) {
          final name = action['name']?.toString() ?? 'Ação';
          final desc = action['desc']?.toString() ?? '';
          return '$name: $desc';
        }
        return action.toString();
      }).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final index = _extractIndex(context);
    final initialName = _extractName(context);

    if (index == null || index.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Monstro')),
        body: const Center(child: Text('Monstro não informado.')),
      );
    }

    final service = DndApiService();

    return FutureBuilder<Map<String, dynamic>>(
      future: service.getMonsterDetail(index),
      builder: (context, snapshot) {
        final appBarTitle =
            snapshot.data?['name']?.toString() ?? initialName ?? 'Monstro';

        return Scaffold(
          appBar: AppBar(title: Text(appBarTitle)),
          body:
              snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.hasError
                  ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Erro ao carregar monstro:\n${snapshot.error}',
                      ),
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
    final name = (data['name'] ?? 'Monstro').toString();
    final size = (data['size'] ?? '-').toString();
    final type = (data['type'] ?? '-').toString();
    final alignment = (data['alignment'] ?? '-').toString();
    final armorClass = _armorClassText(data['armor_class']);
    final hp = (data['hit_points'] ?? '-').toString();
    final speed = _mapToReadableText(data['speed']);
    final cr = (data['challenge_rating'] ?? '-').toString();
    final languages = (data['languages'] ?? '-').toString();

    final stats = {
      'STR': (data['strength'] ?? '-').toString(),
      'DEX': (data['dexterity'] ?? '-').toString(),
      'CON': (data['constitution'] ?? '-').toString(),
      'INT': (data['intelligence'] ?? '-').toString(),
      'WIS': (data['wisdom'] ?? '-').toString(),
      'CHA': (data['charisma'] ?? '-').toString(),
    };

    final actions = _actionList(data['actions']);
    final specialAbilities = _actionList(data['special_abilities']);
    final legendaryActions = _actionList(data['legendary_actions']);

    return Consumer<FavoritesProvider>(
      builder: (context, favorites, child) {
        final favorite = FavoriteItem(
          id: 'monster:$index',
          type: 'Monster',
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
                    DndMonsterImage(
                      imageUrl: data['image']?.toString(),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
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
            Card(
              child: ListTile(
                title: const Text('Classificação'),
                subtitle: Text('$size • $type • $alignment'),
              ),
            ),
            Row(
              children: [
                _statCard('AC', armorClass),
                _statCard('HP', hp),
                _statCard('CR', cr),
              ],
            ),
            Card(
              child: ListTile(
                title: const Text('Velocidade'),
                subtitle: Text(speed),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Idiomas'),
                subtitle: Text(languages),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children:
                      stats.entries
                          .map((e) => Chip(label: Text('${e.key}: ${e.value}')))
                          .toList(),
                ),
              ),
            ),
            _section('Habilidades especiais', specialAbilities),
            _section('Ações', actions),
            _section('Ações lendárias', legendaryActions),
          ],
        );
      },
    );
  }
}
