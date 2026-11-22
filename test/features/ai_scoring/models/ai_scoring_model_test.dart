import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/features/ai_scoring/models/ai_scoring_model.dart';

void main() {
  group('AiScoringRequest', () {
    test('serializes the exact model contract', () {
      const request = AiScoringRequest(
        homeOwnership: 'own',
        loanPurpose: 'education',
        paymentHistory: 3,
        previousLoan: 'no',
        parentalIncomeIdrMonthly: 7500000,
        loanAmountIdr: 5000000,
        workingStudent: 'bekerja_optional',
        courseCredits: 21,
        liability: 2,
        attendance: 96,
        gradeAverage: 3.78,
        parentJob: 'Private Corporate Employee',
        residenceType: 'urban',
      );

      expect(request.toJson(), {
        'Home_Ownership': 'own',
        'Loan_Purpose': 'education',
        'Payment_History': 3,
        'Previous_Loan': 'no',
        'Parental_Income_IDR_Monthly': 7500000,
        'Loan_Amount_IDR': 5000000,
        'Working_Student': 'bekerja_optional',
        'Course_Credits': 21,
        'Liability': 2,
        'Attendance': 96.0,
        'Grade_Average': 3.78,
        'Parent_Job': 'Private Corporate Employee',
        'Residence_Type': 'urban',
      });
    });
  });

  group('AiScoringResponse', () {
    test('parses an integer score as a double', () {
      final response = AiScoringResponse.fromJson({
        'Status Kelayakan': 'Layak',
        'Credit Score': 720,
        'Keterangan': 'Hasil penilaian',
      });

      expect(response.creditScore, 720.0);
      expect(response.eligibilityStatus, 'Layak');
    });

    test('parses a decimal score', () {
      final response = AiScoringResponse.fromJson({
        'Status Kelayakan': 'Layak',
        'Credit Score': 712.45,
        'Keterangan': 'Hasil penilaian',
      });

      expect(response.creditScore, 712.45);
    });

    test('rejects a score outside the documented range', () {
      expect(
        () => AiScoringResponse.fromJson({
          'Status Kelayakan': 'Layak',
          'Credit Score': 99,
          'Keterangan': 'Hasil penilaian',
        }),
        throwsFormatException,
      );
    });

    test('rejects a response missing its explanation', () {
      expect(
        () => AiScoringResponse.fromJson({
          'Status Kelayakan': 'Layak',
          'Credit Score': 720,
        }),
        throwsFormatException,
      );
    });
  });
}
