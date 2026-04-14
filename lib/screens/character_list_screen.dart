import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/character_provider.dart';
import '../routes/app_routes.dart';

class CharacterListScreen extends StatelessWidget {
  const CharacterListScreen({super.key});

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir personagem'),
          content: Text('Deseja excluir "$name"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CharacterProvider>();
    final characters = provider.characters;

    return Scaffold(
      appBar: AppBar(title: const Text('Personagens')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.characterForm);
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
      body:
          characters.isEmpty
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.badge_outlined, size: 72),
                      const SizedBox(height: 16),
                      const Text(
                        'Nenhum personagem criado ainda.',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Crie sua primeira ficha para começar a montar suas batalhas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.characterForm);
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Criar personagem'),
                      ),
                    ],
                  ),
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: characters.length,
                itemBuilder: (context, index) {
                  final character = characters[index];

                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: const CircleAvatar(
                        radius: 24,
                        child: Icon(Icons.badge),
                      ),
                      title: Text(
                        character.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${character.race} • ${character.characterClass} • Nível ${character.level}',
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'details') {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.characterDetail,
                              arguments: character.id,
                            );
                          } else if (value == 'delete') {
                            final confirm = await _confirmDelete(
                              context,
                              character.name,
                            );
                            if (confirm == true) {
                              await context
                                  .read<CharacterProvider>()
                                  .deleteCharacter(character.id);
                            }
                          }
                        },
                        itemBuilder:
                            (context) => const [
                              PopupMenuItem(
                                value: 'details',
                                child: Text('Ver detalhes'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Excluir'),
                              ),
                            ],
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.characterDetail,
                          arguments: character.id,
                        );
                      },
                    ),
                  );
                },
              ),
    );
  }
}
