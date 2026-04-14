import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/character_sheet.dart';
import '../providers/character_provider.dart';

class CharacterDetailScreen extends StatelessWidget {
  const CharacterDetailScreen({super.key});

  String? _extractId(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is String) return args;
    if (args is Map && args['id'] != null) {
      return args['id'].toString();
    }
    return null;
  }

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

  Widget _infoCard(String title, String value) {
    return Card(child: ListTile(title: Text(title), subtitle: Text(value)));
  }

  Widget _attributeChip(String label, int value) {
    return Chip(label: Text('$label: $value'));
  }

  Widget _buildBody(BuildContext context, CharacterSheet character) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const CircleAvatar(radius: 28, child: Icon(Icons.badge)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${character.race} • ${character.characterClass} • Nível ${character.level}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _infoCard('Raça', character.race),
        _infoCard('Classe', character.characterClass),
        _infoCard('Nível', character.level.toString()),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _attributeChip('FOR', character.strength),
                _attributeChip('DES', character.dexterity),
                _attributeChip('CON', character.constitution),
                _attributeChip('INT', character.intelligence),
                _attributeChip('SAB', character.wisdom),
                _attributeChip('CAR', character.charisma),
              ],
            ),
          ),
        ),
        _infoCard('Classe de Armadura', character.armorClass.toString()),
        _infoCard('HP', character.hitPoints.toString()),
        _infoCard('Bônus de ataque', character.attackBonus.toString()),
        _infoCard('Dano', '${character.minDamage} a ${character.maxDamage}'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = _extractId(context);

    if (id == null || id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ficha do personagem')),
        body: const Center(child: Text('Personagem não informado.')),
      );
    }

    final provider = context.watch<CharacterProvider>();
    final character = provider.findById(id);

    if (character == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ficha do personagem')),
        body: const Center(child: Text('Personagem não encontrado.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ficha do personagem'),
        actions: [
          IconButton(
            onPressed: () async {
              final confirm = await _confirmDelete(context, character.name);
              if (confirm == true) {
                await context.read<CharacterProvider>().deleteCharacter(id);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: _buildBody(context, character),
    );
  }
}
