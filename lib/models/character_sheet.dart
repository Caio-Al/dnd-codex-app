class CharacterSheet {
  final String id;
  final String name;
  final String race;
  final String characterClass;
  final int level;
  final int strength;
  final int dexterity;
  final int constitution;
  final int intelligence;
  final int wisdom;
  final int charisma;
  final int armorClass;
  final int hitPoints;
  final int attackBonus;
  final int minDamage;
  final int maxDamage;

  CharacterSheet({
    required this.id,
    required this.name,
    required this.race,
    required this.characterClass,
    required this.level,
    required this.strength,
    required this.dexterity,
    required this.constitution,
    required this.intelligence,
    required this.wisdom,
    required this.charisma,
    required this.armorClass,
    required this.hitPoints,
    required this.attackBonus,
    required this.minDamage,
    required this.maxDamage,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'race': race,
    'characterClass': characterClass,
    'level': level,
    'strength': strength,
    'dexterity': dexterity,
    'constitution': constitution,
    'intelligence': intelligence,
    'wisdom': wisdom,
    'charisma': charisma,
    'armorClass': armorClass,
    'hitPoints': hitPoints,
    'attackBonus': attackBonus,
    'minDamage': minDamage,
    'maxDamage': maxDamage,
  };

  factory CharacterSheet.fromJson(Map<String, dynamic> json) {
    return CharacterSheet(
      id: json['id'],
      name: json['name'],
      race: json['race'],
      characterClass: json['characterClass'],
      level: json['level'],
      strength: json['strength'],
      dexterity: json['dexterity'],
      constitution: json['constitution'],
      intelligence: json['intelligence'],
      wisdom: json['wisdom'],
      charisma: json['charisma'],
      armorClass: json['armorClass'],
      hitPoints: json['hitPoints'],
      attackBonus: json['attackBonus'],
      minDamage: json['minDamage'],
      maxDamage: json['maxDamage'],
    );
  }
}
