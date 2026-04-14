import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'class':
        return Icons.shield;
      case 'spell':
        return Icons.auto_fix_high;
      case 'monster':
        return Icons.pets;
      default:
        return Icons.favorite;
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().favorites;

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body:
          favorites.isEmpty
              ? const Center(child: Text('Nenhum item favoritado ainda.'))
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final item = favorites[index];

                  return Card(
                    child: ListTile(
                      leading: Icon(_iconForType(item.type)),
                      title: Text(item.name),
                      subtitle: Text(item.type),
                      trailing: Text(item.index),
                    ),
                  );
                },
              ),
    );
  }
}
