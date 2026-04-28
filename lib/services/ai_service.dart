import '../models/emergency_model.dart';

class AIService {
  /// Simulates AI priority scoring based on condition and vitals.
  static double calculatePriorityScore(String condition, int age) {
    double score = 50.0;
    
    final criticalTerms = ['cardiac', 'arrest', 'unconscious', 'trauma', 'bleeding', 'accident'];
    for (var term in criticalTerms) {
      if (condition.toLowerCase().contains(term)) score += 30.0;
    }

    if (age > 60 || age < 5) score += 10.0;

    return score.clamp(0.0, 100.0);
  }

  /// Generates a smart summary combining past history and current emergency.
  static String generateSmartSummary(String previousHistory, String currentCondition) {
    return "AI INSIGHT: Patient has history of $previousHistory. Current emergency ($currentCondition) "
           "presents a high risk due to potential complications. Immediate stabilization recommended.";
  }

  /// Estimates if auto-acceptance is safe based on available resources.
  static bool shouldAutoAccept(int availableICU, double priorityScore) {
    // If priority is very high (CRITICAL) and we have even 1 bed, auto-accept.
    if (priorityScore > 85 && availableICU > 0) return true;
    // If moderate priority, only auto-accept if we have plenty of beds.
    if (priorityScore > 50 && availableICU > 5) return true;
    
    return false;
  }
}
