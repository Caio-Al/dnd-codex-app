import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_item.dart';
import '../providers/favorites_provider.dart';
import '../routes/app_routes.dart';
import '../services/dnd_api_service.dart';

enum ExploreCategory { classes, spells, monsters }

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final DndApiService _service = DndApiService();
  final TextEditingController _searchController = TextEditingController();

  ExploreCategory _category = ExploreCategory.classes;
  late Future<List<dynamic>> _futureResults;

  @override
  void initState() {
    super.initState();
    _futureResults = _loadResults();
  }

  Future<List<dynamic>> _loadResults() async {
    final search = _searchController.text.trim();

    switch (_category) {
      case ExploreCategory.classes:
        final results = await _service.getClasses();
        if (search.isEmpty) return results;
        return results.where((item) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          return name.contains(search.toLowerCase());
        }).toList();

      case ExploreCategory.spells:
        return _service.getSpells(name: search);

      case ExploreCategory.monsters:
        return _service.getMonsters(name: search);
    }
  }

  void _refreshResults() {
    setState(() {
      _futureResults = _loadResults();
    });
  }

  String _labelForCategory(ExploreCategory category) {
    switch (category) {
      case ExploreCategory.classes:
        return 'Classes';
      case ExploreCategory.spells:
        return 'Magias';
      case ExploreCategory.monsters:
        return 'Monstros';
    }
  }

  IconData _iconForCategory(ExploreCategory category) {
    switch (category) {
      case ExploreCategory.classes:
        return Icons.shield;
      case ExploreCategory.spells:
        return Icons.auto_fix_high;
      case ExploreCategory.monsters:
        return Icons.pets;
    }
  }

  String _favoriteType() {
    switch (_category) {
      case ExploreCategory.classes:
        return 'Class';
      case ExploreCategory.spells:
        return 'Spell';
      case ExploreCategory.monsters:
        return 'Monster';
    }
  }

  String _favoritePrefix() {
    switch (_category) {
      case ExploreCategory.classes:
        return 'class';
      case ExploreCategory.spells:
        return 'spell';
      case ExploreCategory.monsters:
        return 'monster';
    }
  }

  void _openDetail(Map<String, dynamic> item) {
    final args = {'index': item['index'], 'name': item['name']};

    switch (_category) {
      case ExploreCategory.classes:
        Navigator.pushNamed(context, AppRoutes.classDetail, arguments: args);
        break;
      case ExploreCategory.spells:
        Navigator.pushNamed(context, AppRoutes.spellDetail, arguments: args);
        break;
      case ExploreCategory.monsters:
        Navigator.pushNamed(context, AppRoutes.monsterDetail, arguments: args);
        break;
    }
  }

  Widget _buildCategoryChip(ExploreCategory category) {
    final selected = _category == category;

    return ChoiceChip(
      label: Text(_labelForCategory(category)),
      avatar: Icon(
        _iconForCategory(category),
        size: 18,
        color: selected ? Colors.black : Colors.white,
      ),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _category = category;
          _futureResults = _loadResults();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Explorar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _refreshResults(),
              decoration: InputDecoration(
                hintText: 'Buscar por nome...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _refreshResults,
                  icon: const Icon(Icons.send),
                ),
                filled: true,
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildCategoryChip(ExploreCategory.classes),
                _buildCategoryChip(ExploreCategory.spells),
                _buildCategoryChip(ExploreCategory.monsters),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _futureResults,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('Erro ao carregar dados:\n${snapshot.error}'),
                    ),
                  );
                }

                final results = snapshot.data ?? [];

                if (results.isEmpty) {
                  return const Center(
                    child: Text('Nenhum resultado encontrado.'),
                  );
                }

                return Consumer<FavoritesProvider>(
                  builder: (context, favorites, child) {
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final item = results[index] as Map<String, dynamic>;
                        final itemIndex = (item['index'] ?? '').toString();
                        final itemName =
                            (item['name'] ?? 'Sem nome').toString();
                        final favId = '${_favoritePrefix()}:$itemIndex';
                        final isFav = favorites.isFavorite(favId);

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _openDetail(item),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    child: Icon(_iconForCategory(_category)),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          itemName,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          itemIndex,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      await favorites.toggleFavorite(
                                        FavoriteItem(
                                          id: favId,
                                          type: _favoriteType(),
                                          index: itemIndex,
                                          name: itemName,
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
