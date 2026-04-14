import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/character_sheet.dart';
import '../providers/character_provider.dart';

class CharacterFormScreen extends StatefulWidget {
  const CharacterFormScreen({super.key});

  @override
  State<CharacterFormScreen> createState() => _CharacterFormScreenState();
}

class _CharacterFormScreenState extends State<CharacterFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _levelController = TextEditingController(text: '1');

  final _strengthController = TextEditingController(text: '10');
  final _dexterityController = TextEditingController(text: '10');
  final _constitutionController = TextEditingController(text: '10');
  final _intelligenceController = TextEditingController(text: '10');
  final _wisdomController = TextEditingController(text: '10');
  final _charismaController = TextEditingController(text: '10');

  final _armorClassController = TextEditingController(text: '10');
  final _hitPointsController = TextEditingController(text: '10');
  final _attackBonusController = TextEditingController(text: '2');
  final _minDamageController = TextEditingController(text: '1');
  final _maxDamageController = TextEditingController(text: '6');

  final List<String> _races = [
    'Humano',
    'Elfo',
    'Anão',
    'Halfling',
    'Draconato',
    'Gnomo',
    'Tiefling',
    'Meio-Orc',
    'Meio-Elfo',
  ];

  final List<String> _classes = [
    'Barbarian',
    'Bard',
    'Cleric',
    'Druid',
    'Fighter',
    'Monk',
    'Paladin',
    'Ranger',
    'Rogue',
    'Sorcerer',
    'Warlock',
    'Wizard',
  ];

  String? _selectedRace = 'Humano';
  String? _selectedClass = 'Fighter';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _levelController.dispose();
    _strengthController.dispose();
    _dexterityController.dispose();
    _constitutionController.dispose();
    _intelligenceController.dispose();
    _wisdomController.dispose();
    _charismaController.dispose();
    _armorClassController.dispose();
    _hitPointsController.dispose();
    _attackBonusController.dispose();
    _minDamageController.dispose();
    _maxDamageController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, {String fieldName = 'Campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName é obrigatório';
    }
    return null;
  }

  String? _intValidator(String? value, {String fieldName = 'Campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName é obrigatório';
    }
    if (int.tryParse(value) == null) {
      return '$fieldName deve ser numérico';
    }
    return null;
  }

  Future<void> _saveCharacter() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRace == null || _selectedClass == null) return;

    final minDamage = int.parse(_minDamageController.text);
    final maxDamage = int.parse(_maxDamageController.text);

    if (maxDamage < minDamage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O dano máximo não pode ser menor que o dano mínimo.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final character = CharacterSheet(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      race: _selectedRace!,
      characterClass: _selectedClass!,
      level: int.parse(_levelController.text),
      strength: int.parse(_strengthController.text),
      dexterity: int.parse(_dexterityController.text),
      constitution: int.parse(_constitutionController.text),
      intelligence: int.parse(_intelligenceController.text),
      wisdom: int.parse(_wisdomController.text),
      charisma: int.parse(_charismaController.text),
      armorClass: int.parse(_armorClassController.text),
      hitPoints: int.parse(_hitPointsController.text),
      attackBonus: int.parse(_attackBonusController.text),
      minDamage: minDamage,
      maxDamage: maxDamage,
    );

    await context.read<CharacterProvider>().addCharacter(character);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Personagem salvo com sucesso!')),
    );

    Navigator.pop(context);
  }

  Widget _buildNumberField(
    String label,
    TextEditingController controller, {
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      validator: (value) => _intValidator(value, fieldName: label),
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar personagem')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionTitle('Informações básicas'),
            TextFormField(
              controller: _nameController,
              validator:
                  (value) => _requiredValidator(value, fieldName: 'Nome'),
              decoration: const InputDecoration(
                labelText: 'Nome',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedRace,
              items:
                  _races
                      .map(
                        (race) =>
                            DropdownMenuItem(value: race, child: Text(race)),
                      )
                      .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRace = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Raça',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedClass,
              items:
                  _classes
                      .map(
                        (characterClass) => DropdownMenuItem(
                          value: characterClass,
                          child: Text(characterClass),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedClass = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Classe',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            _buildNumberField('Nível', _levelController),

            const SizedBox(height: 20),
            _buildSectionTitle('Atributos'),

            Row(
              children: [
                Expanded(
                  child: _buildNumberField('Força', _strengthController),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNumberField('Destreza', _dexterityController),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    'Constituição',
                    _constitutionController,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNumberField(
                    'Inteligência',
                    _intelligenceController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField('Sabedoria', _wisdomController),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNumberField('Carisma', _charismaController),
                ),
              ],
            ),

            const SizedBox(height: 20),
            _buildSectionTitle('Combate'),

            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    'Classe de Armadura',
                    _armorClassController,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildNumberField('HP', _hitPointsController)),
              ],
            ),
            const SizedBox(height: 12),
            _buildNumberField('Bônus de ataque', _attackBonusController),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField('Dano mínimo', _minDamageController),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNumberField('Dano máximo', _maxDamageController),
                ),
              ],
            ),

            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveCharacter,
              icon:
                  _isSaving
                      ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.save),
              label: Text(_isSaving ? 'Salvando...' : 'Salvar personagem'),
            ),
          ],
        ),
      ),
    );
  }
}
