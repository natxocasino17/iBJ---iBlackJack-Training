/// Illustrious 18 (I18) + Fab 4 deviations from Basic Strategy
/// based on the True Count (Hi-Lo system).
///
/// Format: {deviation_id: {dealerUpcard, playerCondition, tcIndex, deviationAction, basicAction}}
class Deviations {
  static const List<DeviationRule> illustrious18 = [
    // Insurance: Take if TC >= +3
    DeviationRule(
      id: 'insurance',
      description: 'Seguro (Insurance)',
      playerCondition: 'Cualquier mano',
      dealerUpcard: 11,
      trueCountThreshold: 3,
      deviationAction: 'Insurance',
      basicStrategyAction: 'No Insurance',
      above: true,
    ),
    // 16 vs 10: Stand if TC >= 0
    DeviationRule(
      id: '16v10',
      description: '16 vs 10',
      playerCondition: 'Hard 16',
      dealerUpcard: 10,
      trueCountThreshold: 0,
      deviationAction: 'S',
      basicStrategyAction: 'R',
      above: true,
    ),
    // 15 vs 10: Stand if TC >= +4 (or Surrender at TC >= 0)
    DeviationRule(
      id: '15v10',
      description: '15 vs 10',
      playerCondition: 'Hard 15',
      dealerUpcard: 10,
      trueCountThreshold: 4,
      deviationAction: 'S',
      basicStrategyAction: 'R',
      above: true,
    ),
    // 10,10 vs 5: Split if TC >= +5
    DeviationRule(
      id: 'TT_v5',
      description: '10-10 vs 5',
      playerCondition: 'Par de 10s',
      dealerUpcard: 5,
      trueCountThreshold: 5,
      deviationAction: 'P',
      basicStrategyAction: 'S',
      above: true,
    ),
    // 10,10 vs 6: Split if TC >= +4
    DeviationRule(
      id: 'TT_v6',
      description: '10-10 vs 6',
      playerCondition: 'Par de 10s',
      dealerUpcard: 6,
      trueCountThreshold: 4,
      deviationAction: 'P',
      basicStrategyAction: 'S',
      above: true,
    ),
    // 10 vs 10: Double if TC >= +4
    DeviationRule(
      id: '10vT',
      description: 'Hard 10 vs 10',
      playerCondition: 'Hard 10',
      dealerUpcard: 10,
      trueCountThreshold: 4,
      deviationAction: 'D',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 12 vs 3: Stand if TC >= +2
    DeviationRule(
      id: '12v3',
      description: '12 vs 3',
      playerCondition: 'Hard 12',
      dealerUpcard: 3,
      trueCountThreshold: 2,
      deviationAction: 'S',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 12 vs 2: Stand if TC >= +3
    DeviationRule(
      id: '12v2',
      description: '12 vs 2',
      playerCondition: 'Hard 12',
      dealerUpcard: 2,
      trueCountThreshold: 3,
      deviationAction: 'S',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 11 vs A: Double if TC >= +1
    DeviationRule(
      id: '11vA',
      description: '11 vs As',
      playerCondition: 'Hard 11',
      dealerUpcard: 11,
      trueCountThreshold: 1,
      deviationAction: 'D',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 9 vs 2: Double if TC >= +1
    DeviationRule(
      id: '9v2',
      description: '9 vs 2',
      playerCondition: 'Hard 9',
      dealerUpcard: 2,
      trueCountThreshold: 1,
      deviationAction: 'D',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 10 vs A: Double if TC >= +4
    DeviationRule(
      id: '10vA',
      description: 'Hard 10 vs As',
      playerCondition: 'Hard 10',
      dealerUpcard: 11,
      trueCountThreshold: 4,
      deviationAction: 'D',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 9 vs 7: Double if TC >= +3
    DeviationRule(
      id: '9v7',
      description: '9 vs 7',
      playerCondition: 'Hard 9',
      dealerUpcard: 7,
      trueCountThreshold: 3,
      deviationAction: 'D',
      basicStrategyAction: 'H',
      above: true,
    ),
    // 16 vs 9: Stand if TC >= +5
    DeviationRule(
      id: '16v9',
      description: '16 vs 9',
      playerCondition: 'Hard 16',
      dealerUpcard: 9,
      trueCountThreshold: 5,
      deviationAction: 'S',
      basicStrategyAction: 'R',
      above: true,
    ),
    // 13 vs 2: Stand if TC >= -1
    DeviationRule(
      id: '13v2',
      description: '13 vs 2',
      playerCondition: 'Hard 13',
      dealerUpcard: 2,
      trueCountThreshold: -1,
      deviationAction: 'S',
      basicStrategyAction: 'S',
      above: true,
    ),
    // 12 vs 4: Stand if TC >= 0
    DeviationRule(
      id: '12v4',
      description: '12 vs 4',
      playerCondition: 'Hard 12',
      dealerUpcard: 4,
      trueCountThreshold: 0,
      deviationAction: 'S',
      basicStrategyAction: 'S',
      above: true,
    ),
    // 12 vs 5: Stand if TC >= -2
    DeviationRule(
      id: '12v5',
      description: '12 vs 5',
      playerCondition: 'Hard 12',
      dealerUpcard: 5,
      trueCountThreshold: -2,
      deviationAction: 'S',
      basicStrategyAction: 'S',
      above: true,
    ),
    // 12 vs 6: Stand if TC >= -1
    DeviationRule(
      id: '12v6',
      description: '12 vs 6',
      playerCondition: 'Hard 12',
      dealerUpcard: 6,
      trueCountThreshold: -1,
      deviationAction: 'S',
      basicStrategyAction: 'S',
      above: true,
    ),
    // 13 vs 3: Stand if TC >= -2
    DeviationRule(
      id: '13v3',
      description: '13 vs 3',
      playerCondition: 'Hard 13',
      dealerUpcard: 3,
      trueCountThreshold: -2,
      deviationAction: 'S',
      basicStrategyAction: 'S',
      above: true,
    ),
  ];

  // Fab 4 (Late Surrender deviations)
  static const List<DeviationRule> fab4 = [
    DeviationRule(
      id: 'fab4_14v10',
      description: '14 vs 10 (Fab 4)',
      playerCondition: 'Hard 14',
      dealerUpcard: 10,
      trueCountThreshold: 3,
      deviationAction: 'R',
      basicStrategyAction: 'S',
      above: true,
    ),
    DeviationRule(
      id: 'fab4_15v10',
      description: '15 vs 10 (Fab 4)',
      playerCondition: 'Hard 15',
      dealerUpcard: 10,
      trueCountThreshold: 0,
      deviationAction: 'R',
      basicStrategyAction: 'H',
      above: true,
    ),
    DeviationRule(
      id: 'fab4_15v9',
      description: '15 vs 9 (Fab 4)',
      playerCondition: 'Hard 15',
      dealerUpcard: 9,
      trueCountThreshold: 2,
      deviationAction: 'R',
      basicStrategyAction: 'H',
      above: true,
    ),
    DeviationRule(
      id: 'fab4_15vA',
      description: '15 vs As (Fab 4)',
      playerCondition: 'Hard 15',
      dealerUpcard: 11,
      trueCountThreshold: 1,
      deviationAction: 'R',
      basicStrategyAction: 'H',
      above: true,
    ),
  ];

  /// Returns the deviation action if applicable, or null if basic strategy should be used.
  static String? getDeviation({
    required int playerValue,
    required bool isSoft,
    required bool isPair,
    required int dealerUpcard,
    required double trueCount,
    required bool canSurrender,
  }) {
    final allRules = [...illustrious18, ...fab4];

    for (final rule in allRules) {
      if (rule.dealerUpcard != dealerUpcard) continue;

      bool conditionMet = false;
      switch (rule.playerCondition) {
        case 'Hard 8': conditionMet = !isSoft && !isPair && playerValue == 8; break;
        case 'Hard 9': conditionMet = !isSoft && !isPair && playerValue == 9; break;
        case 'Hard 10': conditionMet = !isSoft && !isPair && playerValue == 10; break;
        case 'Hard 11': conditionMet = !isSoft && !isPair && playerValue == 11; break;
        case 'Hard 12': conditionMet = !isSoft && !isPair && playerValue == 12; break;
        case 'Hard 13': conditionMet = !isSoft && !isPair && playerValue == 13; break;
        case 'Hard 14': conditionMet = !isSoft && !isPair && playerValue == 14; break;
        case 'Hard 15': conditionMet = !isSoft && !isPair && playerValue == 15; break;
        case 'Hard 16': conditionMet = !isSoft && !isPair && playerValue == 16; break;
        case 'Par de 10s': conditionMet = isPair && playerValue == 20; break;
        case 'Cualquier mano': conditionMet = true; break;
        default: conditionMet = false;
      }

      if (!conditionMet) continue;

      final tcMet = rule.above
          ? trueCount >= rule.trueCountThreshold
          : trueCount <= rule.trueCountThreshold;

      if (!tcMet) continue;

      // Don't suggest surrender if not available
      if (rule.deviationAction == 'R' && !canSurrender) continue;

      return rule.deviationAction;
    }
    return null;
  }

  static bool shouldTakeInsurance(double trueCount) => trueCount >= 3.0;
}

class DeviationRule {
  final String id;
  final String description;
  final String playerCondition;
  final int dealerUpcard;
  final double trueCountThreshold;
  final String deviationAction;
  final String basicStrategyAction;
  final bool above; // true = deviate when TC >= threshold, false = when TC <=

  const DeviationRule({
    required this.id,
    required this.description,
    required this.playerCondition,
    required this.dealerUpcard,
    required this.trueCountThreshold,
    required this.deviationAction,
    required this.basicStrategyAction,
    required this.above,
  });
}
