import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_item.dart';
import '../providers/favorites_provider.dart';
import '../services/dnd_api_service.dart';

class ClassDetailScreen extends StatelessWidget {
  const ClassDetailScreen({super.key});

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

  List<String> _extractNames(dynamic value) {
    if (value is List) {
      return value
          .map((item) {
            if (item is Map<String, dynamic>) {
              return (item['name'] ?? item['index'] ?? '').toString();
            }
            return item.toString();
          })
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  Widget _buildSection(String title, List<String> items) {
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
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• $item'),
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
        appBar: AppBar(title: const Text('Classe')),
        body: const Center(child: Text('Classe não informada.')),
      );
    }

    final service = DndApiService();

    return FutureBuilder<Map<String, dynamic>>(
      future: service.getClassDetail(index),
      builder: (context, snapshot) {
        final appBarTitle =
            snapshot.data?['name']?.toString() ?? initialName ?? 'Classe';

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
                        'Erro ao carregar classe:\n${snapshot.error}',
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
    final name = (data['name'] ?? 'Classe').toString();
    final hitDie = data['hit_die']?.toString() ?? '-';
    final proficiencies = _extractNames(data['proficiencies']);
    final savingThrows = _extractNames(data['saving_throws']);
    final subclasses = _extractNames(data['subclasses']);

    final spellcasting = data['spellcasting'];
    final spellcastingInfo = <String>[];
    if (spellcasting is Map<String, dynamic>) {
      if (spellcasting['spellcasting_ability'] != null) {
        spellcastingInfo.add(
          'Atributo de conjuração: ${spellcasting['spellcasting_ability']['name']}',
        );
      }
      if (spellcasting['info'] is List) {
        for (final item in spellcasting['info']) {
          if (item is Map<String, dynamic> && item['desc'] != null) {
            spellcastingInfo.add(item['desc'].toString());
          }
        }
      }
    }

    return Consumer<FavoritesProvider>(
      builder: (context, favorites, child) {
        final favorite = FavoriteItem(
          id: 'class:$index',
          type: 'Class',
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          child: Icon(Icons.shield),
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
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        Chip(label: Text('Hit Die: d$hitDie')),
                        Chip(label: Text('Index: $index')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _buildSection('Proficiências', proficiencies),
            _buildSection('Saving Throws', savingThrows),
            _buildSection('Subclasses', subclasses),
            _buildSection('Spellcasting', spellcastingInfo),
          ],
        );
      },
    );
  }
}
