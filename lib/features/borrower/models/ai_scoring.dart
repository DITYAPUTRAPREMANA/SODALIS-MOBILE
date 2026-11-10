class AiScoringInput {
  const AiScoringInput({
    required this.amount,
    required this.tenor,
    required this.purpose,
    required this.major,
    required this.homeOwnership,
    required this.parentJob,
    required this.residenceType,
    required this.previousLoan,
    required this.workingStudent,
    required this.paymentHistoryMonths,
    required this.parentalIncome,
    required this.sks,
    required this.attendance,
    required this.gpa,
    required this.dependents,
  });

  final int amount;
  final int tenor;
  final String purpose;
  final String major;
  final String homeOwnership;
  final String parentJob;
  final String residenceType;
  final bool previousLoan;
  final bool workingStudent;
  final int paymentHistoryMonths;
  final int parentalIncome;
  final int sks;
  final double attendance;
  final double gpa;
  final int dependents;
}

class AiScoringResult {
  const AiScoringResult({
    required this.score,
    required this.maxScore,
    required this.tier,
    required this.riskLevel,
    required this.apr,
    required this.recommendedMaxAmount,
    required this.approvalProbability,
    required this.summary,
    required this.keyFactors,
  });

  final int score;
  final int maxScore;
  final String tier;
  final String riskLevel;
  final double apr;
  final int recommendedMaxAmount;
  final double approvalProbability;
  final String summary;
  final List<String> keyFactors;
}

