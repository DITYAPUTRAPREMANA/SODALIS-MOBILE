class AiScoringRequest {
  const AiScoringRequest({
    required this.homeOwnership,
    required this.loanPurpose,
    required this.paymentHistory,
    required this.previousLoan,
    required this.parentalIncomeIdrMonthly,
    required this.loanAmountIdr,
    required this.workingStudent,
    required this.courseCredits,
    required this.liability,
    required this.attendance,
    required this.gradeAverage,
    required this.parentJob,
    required this.residenceType,
  });

  final String homeOwnership;
  final String loanPurpose;
  final int paymentHistory;
  final String previousLoan;
  final int parentalIncomeIdrMonthly;
  final int loanAmountIdr;
  final String workingStudent;
  final int courseCredits;
  final int liability;
  final double attendance;
  final double gradeAverage;
  final String parentJob;
  final String residenceType;

  Map<String, dynamic> toJson() => {
    'Home_Ownership': homeOwnership,
    'Loan_Purpose': loanPurpose,
    'Payment_History': paymentHistory,
    'Previous_Loan': previousLoan,
    'Parental_Income_IDR_Monthly': parentalIncomeIdrMonthly,
    'Loan_Amount_IDR': loanAmountIdr,
    'Working_Student': workingStudent,
    'Course_Credits': courseCredits,
    'Liability': liability,
    'Attendance': attendance,
    'Grade_Average': gradeAverage,
    'Parent_Job': parentJob,
    'Residence_Type': residenceType,
  };
}

class AiScoringResponse {
  const AiScoringResponse({
    required this.eligibilityStatus,
    required this.creditScore,
    required this.explanation,
  });

  final String eligibilityStatus;
  final double creditScore;
  final String explanation;

  factory AiScoringResponse.fromJson(Map<String, dynamic> json) {
    final status = json['Status Kelayakan'];
    final rawScore = json['Credit Score'];
    final explanation = json['Keterangan'];

    if (status is! String || status.trim().isEmpty) {
      throw const FormatException(
        'Model response is missing a valid "Status Kelayakan" field.',
      );
    }
    if (rawScore is! num ||
        !rawScore.isFinite ||
        rawScore < 300 ||
        rawScore > 850) {
      throw const FormatException(
        'Model response is missing a valid "Credit Score" from 300 to 850.',
      );
    }
    if (explanation is! String || explanation.trim().isEmpty) {
      throw const FormatException(
        'Model response is missing a valid "Keterangan" field.',
      );
    }

    return AiScoringResponse(
      eligibilityStatus: status.trim(),
      creditScore: rawScore.toDouble(),
      explanation: explanation.trim(),
    );
  }
}
