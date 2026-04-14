import 'dart:math';

class Combatant {
  final int hp;
  final int ac;
  final int attackBonus;
  final int minDamage;
  final int maxDamage;
  final int attacksPerRound;
  final int initiativeBonus;

  Combatant({
    required this.hp,
    required this.ac,
    required this.attackBonus,
    required this.minDamage,
    required this.maxDamage,
    required this.attacksPerRound,
    required this.initiativeBonus,
  });
}

class BattleResult {
  final double winChance;
  final String difficulty;
  final String analysis;

  BattleResult({
    required this.winChance,
    required this.difficulty,
    required this.analysis,
  });
}

class BattleCalculator {
  static BattleResult calculate({
    required Combatant character,
    required Combatant monster,
    int simulations = 1000,
  }) {
    final rng = Random();
    int wins = 0;

    for (int i = 0; i < simulations; i++) {
      if (_simulate(character, monster, rng)) wins++;
    }

    final winChance = (wins / simulations) * 100;

    String difficulty;
    if (winChance < 25) {
      difficulty = 'Quase impossível';
    } else if (winChance < 45) {
      difficulty = 'Muito desfavorável';
    } else if (winChance < 60) {
      difficulty = 'Equilibrada';
    } else if (winChance < 75) {
      difficulty = 'Boa chance';
    } else {
      difficulty = 'Muito favorável';
    }

    final analysis =
        'Personagem com ${character.hp} HP e AC ${character.ac} contra inimigo com ${monster.hp} HP e AC ${monster.ac}.';

    return BattleResult(
      winChance: winChance,
      difficulty: difficulty,
      analysis: analysis,
    );
  }

  static bool _simulate(Combatant a, Combatant b, Random rng) {
    double hpA = a.hp.toDouble();
    double hpB = b.hp.toDouble();

    bool aStarts =
        (rng.nextInt(20) + 1 + a.initiativeBonus) >=
        (rng.nextInt(20) + 1 + b.initiativeBonus);

    for (int round = 0; round < 20; round++) {
      if (aStarts) {
        hpB = _attack(a, b, hpB, rng);
        if (hpB <= 0) return true;
        hpA = _attack(b, a, hpA, rng);
        if (hpA <= 0) return false;
      } else {
        hpA = _attack(b, a, hpA, rng);
        if (hpA <= 0) return false;
        hpB = _attack(a, b, hpB, rng);
        if (hpB <= 0) return true;
      }
    }

    return hpA > hpB;
  }

  static double _attack(
    Combatant attacker,
    Combatant defender,
    double targetHp,
    Random rng,
  ) {
    for (int i = 0; i < attacker.attacksPerRound; i++) {
      final roll = rng.nextInt(20) + 1;
      final hit = roll == 20 || (roll + attacker.attackBonus >= defender.ac);

      if (hit) {
        final damage =
            attacker.minDamage +
            rng.nextInt(attacker.maxDamage - attacker.minDamage + 1);
        targetHp -= damage;
        if (targetHp <= 0) break;
      }
    }

    return targetHp;
  }
}
