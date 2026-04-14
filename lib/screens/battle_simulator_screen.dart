import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/battle_calculator.dart';
import '../models/character_sheet.dart';
import '../providers/character_provider.dart';
import '../services/dnd_api_service.dart';

class BattleSimulatorScreen extends StatefulWidget {
  const BattleSimulatorScreen({super.key});

  @override
  State<BattleSimulatorScreen> createState() => _BattleSimulatorScreenState();
}

class _BattleSimulatorScreenState extends State<BattleSimulatorScreen> {
  final DndApiService _service = DndApiService();
  final TextEditingController _monsterSearchController =
      TextEditingController();

  String? _selectedCharacterId;
  List<dynamic> _monsterResults = [];
  Map<String, dynamic>? _selectedMonsterSummary;
  Map<String, dynamic>? _selectedMonsterDetail;
  BattleResult? _battleResult;

  bool _isSearching = false;
  bool _isLoadingMonster = false;
  bool _isCalculating = false;

  String? _errorMessage;

  @override
  void dispose() {
    _monsterSearchController.dispose();
    super.dispose();
  }

  Future<void> _searchMonsters() async {
    final query = _monsterSearchController.text.trim();

    if (query.isEmpty) {
      setState(() {
        _monsterResults = [];
        _selectedMonsterSummary = null;
        _selectedMonsterDetail = null;
        _battleResult = null;
        _errorMessage = 'Digite o nome de um monstro para pesquisar.';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _battleResult = null;
    });

    try {
      final results = await _service.getMonsters(name: query);

      setState(() {
        _monsterResults = results;
        if (results.isEmpty) {
          _errorMessage = 'Nenhum monstro encontrado.';
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao buscar monstros: $e';
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  Future<void> _selectMonster(Map<String, dynamic> monsterSummary) async {
    final index = (monsterSummary['index'] ?? '').toString();
    if (index.isEmpty) return;

    setState(() {
      _isLoadingMonster = true;
      _selectedMonsterSummary = monsterSummary;
      _selectedMonsterDetail = null;
      _battleResult = null;
      _errorMessage = null;
    });

    try {
      final detail = await _service.getMonsterDetail(index);

      setState(() {
        _selectedMonsterDetail = detail;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar detalhes do monstro: $e';
      });
    } finally {
      setState(() {
        _isLoadingMonster = false;
      });
    }
  }

  Future<void> _calculateBattle() async {
    final provider = context.read<CharacterProvider>();

    if (_selectedCharacterId == null || _selectedCharacterId!.isEmpty) {
      setState(() {
        _errorMessage = 'Selecione um personagem.';
      });
      return;
    }

    if (_selectedMonsterDetail == null) {
      setState(() {
        _errorMessage = 'Selecione um monstro.';
      });
      return;
    }

    final character = provider.findById(_selectedCharacterId!);
    if (character == null) {
      setState(() {
        _errorMessage = 'Personagem não encontrado.';
      });
      return;
    }

    setState(() {
      _isCalculating = true;
      _errorMessage = null;
      _battleResult = null;
    });

    try {
      final characterCombatant = _characterToCombatant(character);
      final monsterCombatant = _monsterToCombatant(_selectedMonsterDetail!);

      final result = BattleCalculator.calculate(
        character: characterCombatant,
        monster: monsterCombatant,
      );

      setState(() {
        _battleResult = result;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao calcular batalha: $e';
      });
    } finally {
      setState(() {
        _isCalculating = false;
      });
    }
  }

  Combatant _characterToCombatant(CharacterSheet character) {
    return Combatant(
      hp: character.hitPoints,
      ac: character.armorClass,
      attackBonus: character.attackBonus,
      minDamage: character.minDamage,
      maxDamage: character.maxDamage,
      attacksPerRound: 1,
      initiativeBonus: _modifier(character.dexterity),
    );
  }

  Combatant _monsterToCombatant(Map<String, dynamic> monster) {
    final hp = _intValue(monster['hit_points'], fallback: 1);
    final ac = _extractArmorClass(monster['armor_class']);
    final dex = _intValue(monster['dexterity'], fallback: 10);
    final str = _intValue(monster['strength'], fallback: 10);

    final actions =
        monster['actions'] is List
            ? List<Map<String, dynamic>>.from(monster['actions'])
            : <Map<String, dynamic>>[];

    final attacksPerRound = _extractAttacksPerRound(actions);
    final bestAttack = _extractBestAttack(actions);

    final attackBonus =
        bestAttack['attackBonus'] as int? ??
        (_modifier(str) > _modifier(dex) ? _modifier(str) : _modifier(dex)) +
            _proficiencyFromCr(monster['challenge_rating']);

    final minDamage = bestAttack['minDamage'] as int? ?? 1;
    final maxDamage = bestAttack['maxDamage'] as int? ?? 4;

    return Combatant(
      hp: hp,
      ac: ac,
      attackBonus: attackBonus,
      minDamage: minDamage,
      maxDamage: maxDamage < minDamage ? minDamage : maxDamage,
      attacksPerRound: attacksPerRound,
      initiativeBonus: _modifier(dex),
    );
  }

  int _modifier(int score) {
    return ((score - 10) / 2).floor();
  }

  int _intValue(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  int _extractArmorClass(dynamic armorClass) {
    if (armorClass is int) return armorClass;

    if (armorClass is List && armorClass.isNotEmpty) {
      final first = armorClass.first;
      if (first is Map<String, dynamic>) {
        return _intValue(first['value'], fallback: 10);
      }
      return _intValue(first, fallback: 10);
    }

    return 10;
  }

  int _proficiencyFromCr(dynamic crValue) {
    final text = crValue?.toString() ?? '0';

    if (text.contains('/')) {
      return 2;
    }

    final cr = double.tryParse(text) ?? 0;

    if (cr <= 4) return 2;
    if (cr <= 8) return 3;
    if (cr <= 12) return 4;
    if (cr <= 16) return 5;
    if (cr <= 20) return 6;
    if (cr <= 24) return 7;
    if (cr <= 28) return 8;
    return 9;
  }

  int _extractAttacksPerRound(List<Map<String, dynamic>> actions) {
    for (final action in actions) {
      final name = (action['name'] ?? '').toString().toLowerCase();
      final desc = (action['desc'] ?? '').toString().toLowerCase();

      if (name.contains('multiattack')) {
        final directNumber = RegExp(r'(\d+)').firstMatch(desc);
        if (directNumber != null) {
          return int.tryParse(directNumber.group(1)!) ?? 2;
        }

        final wordMap = {
          'one': 1,
          'two': 2,
          'three': 3,
          'four': 4,
          'five': 5,
          'six': 6,
          'seven': 7,
          'eight': 8,
          'nine': 9,
          'ten': 10,
        };

        for (final entry in wordMap.entries) {
          if (desc.contains(entry.key)) {
            return entry.value;
          }
        }

        return 2;
      }
    }

    return 1;
  }

  Map<String, int?> _extractBestAttack(List<Map<String, dynamic>> actions) {
    int? bestAttackBonus;
    int bestMinDamage = 1;
    int bestMaxDamage = 4;

    for (final action in actions) {
      final name = (action['name'] ?? '').toString().toLowerCase();
      if (name.contains('multiattack')) continue;

      final attackBonus = _intValue(action['attack_bonus'], fallback: 0);
      final damageData = _extractDamageRange(action);

      final minDamage = damageData['minDamage'] ?? 1;
      final maxDamage = damageData['maxDamage'] ?? 4;

      if (maxDamage > bestMaxDamage) {
        bestMaxDamage = maxDamage;
        bestMinDamage = minDamage;
        bestAttackBonus = attackBonus > 0 ? attackBonus : null;
      }
    }

    return {
      'attackBonus': bestAttackBonus,
      'minDamage': bestMinDamage,
      'maxDamage': bestMaxDamage,
    };
  }

  Map<String, int?> _extractDamageRange(Map<String, dynamic> action) {
    int minDamage = 0;
    int maxDamage = 0;

    final damageList = action['damage'];

    if (damageList is List && damageList.isNotEmpty) {
      for (final item in damageList) {
        if (item is Map<String, dynamic>) {
          final damageDice = (item['damage_dice'] ?? '').toString();
          final damageBonus = _intValue(item['damage_bonus'], fallback: 0);

          final parsed = _parseDiceExpression(damageDice);
          minDamage += (parsed['min'] ?? 0) + damageBonus;
          maxDamage += (parsed['max'] ?? 0) + damageBonus;
        }
      }
    }

    if (maxDamage == 0) {
      final desc = (action['desc'] ?? '').toString();
      final matches = RegExp(r'(\d+)d(\d+)(\s*\+\s*(\d+))?').allMatches(desc);

      for (final match in matches) {
        final count = int.tryParse(match.group(1) ?? '') ?? 0;
        final sides = int.tryParse(match.group(2) ?? '') ?? 0;
        final bonus = int.tryParse(match.group(4) ?? '') ?? 0;

        if (count > 0 && sides > 0) {
          minDamage += count + bonus;
          maxDamage += (count * sides) + bonus;
        }
      }
    }

    if (maxDamage == 0) {
      minDamage = 1;
      maxDamage = 4;
    }

    return {'minDamage': minDamage, 'maxDamage': maxDamage};
  }

  Map<String, int> _parseDiceExpression(String dice) {
    final match = RegExp(r'(\d+)d(\d+)').firstMatch(dice);

    if (match == null) {
      return {'min': 0, 'max': 0};
    }

    final count = int.tryParse(match.group(1) ?? '') ?? 0;
    final sides = int.tryParse(match.group(2) ?? '') ?? 0;

    if (count <= 0 || sides <= 0) {
      return {'min': 0, 'max': 0};
    }

    return {'min': count, 'max': count * sides};
  }

  String _selectedMonsterName() {
    return (_selectedMonsterDetail?['name'] ??
            _selectedMonsterSummary?['name'] ??
            'Monstro')
        .toString();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMonsterInfoCard() {
    if (_selectedMonsterDetail == null) {
      return const SizedBox.shrink();
    }

    final monster = _selectedMonsterDetail!;
    final ac = _extractArmorClass(monster['armor_class']);
    final hp = _intValue(monster['hit_points'], fallback: 0);
    final cr = (monster['challenge_rating'] ?? '-').toString();
    final type = (monster['type'] ?? '-').toString();
    final alignment = (monster['alignment'] ?? '-').toString();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedMonsterName(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('$type • $alignment'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(label: Text('AC: $ac')),
                Chip(label: Text('HP: $hp')),
                Chip(label: Text('CR: $cr')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBattleResultCard() {
    if (_battleResult == null) {
      return const SizedBox.shrink();
    }

    final result = _battleResult!;
    final chanceText = '${result.winChance.toStringAsFixed(1)}%';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resultado da simulação',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Chance estimada de vitória: $chanceText',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Dificuldade: ${result.difficulty}'),
            const SizedBox(height: 10),
            Text(result.analysis),
            const SizedBox(height: 12),
            const Text(
              'Observação: esta é uma estimativa simplificada, não uma regra oficial de D&D.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final characters = context.watch<CharacterProvider>().characters;

    return Scaffold(
      appBar: AppBar(title: const Text('Simulador de batalha')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('1. Escolha um personagem'),

          if (characters.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'Você ainda não tem personagens salvos. Crie uma ficha antes de usar o simulador.',
                ),
              ),
            )
          else
            DropdownButtonFormField<String>(
              value: _selectedCharacterId,
              items:
                  characters
                      .map(
                        (character) => DropdownMenuItem(
                          value: character.id,
                          child: Text(
                            '${character.name} • ${character.characterClass} • Nível ${character.level}',
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCharacterId = value;
                  _battleResult = null;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Personagem',
                border: OutlineInputBorder(),
              ),
            ),

          const SizedBox(height: 20),
          _buildSectionTitle('2. Pesquise um monstro'),

          TextField(
            controller: _monsterSearchController,
            onSubmitted: (_) => _searchMonsters(),
            decoration: InputDecoration(
              hintText: 'Ex: goblin, dragon, ogre...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: _isSearching ? null : _searchMonsters,
                icon: const Icon(Icons.send),
              ),
              border: const OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          if (_isSearching)
            const Center(child: CircularProgressIndicator())
          else if (_monsterResults.isNotEmpty)
            Card(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _monsterResults.length,
                  itemBuilder: (context, index) {
                    final monster =
                        _monsterResults[index] as Map<String, dynamic>;
                    final name = (monster['name'] ?? 'Sem nome').toString();
                    final itemIndex = (monster['index'] ?? '').toString();
                    final isSelected =
                        _selectedMonsterSummary?['index'] == monster['index'];

                    return ListTile(
                      selected: isSelected,
                      leading: const Icon(Icons.pets),
                      title: Text(name),
                      subtitle: Text(itemIndex),
                      trailing:
                          isSelected ? const Icon(Icons.check_circle) : null,
                      onTap: () => _selectMonster(monster),
                    );
                  },
                ),
              ),
            ),

          const SizedBox(height: 12),

          if (_isLoadingMonster)
            const Center(child: CircularProgressIndicator()),

          _buildMonsterInfoCard(),

          const SizedBox(height: 20),
          _buildSectionTitle('3. Simular batalha'),

          ElevatedButton.icon(
            onPressed:
                (characters.isEmpty || _isCalculating)
                    ? null
                    : _calculateBattle,
            icon:
                _isCalculating
                    ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.sports_martial_arts),
            label: Text(
              _isCalculating ? 'Calculando...' : 'Calcular chance de vitória',
            ),
          ),

          const SizedBox(height: 16),

          if (_errorMessage != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_errorMessage!),
              ),
            ),

          _buildBattleResultCard(),
        ],
      ),
    );
  }
}
