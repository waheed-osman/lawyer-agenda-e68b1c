import 'package:flutter_test/flutter_test.dart';
import 'package:lawyer_agenda/models/financial_model.dart';

void main() {
  group('FinancialModel Calculations Test', () {
    test('Calculate remaining amount correctly', () {
      final financial = FinancialModel(
        id: 'f1',
        caseId: 'c1',
        caseNumber: '100 لسنة 2024',
        clientName: 'أحمد محمد',
        totalAmount: 15000.0,
        paidAmount: 5000.0,
        date: DateTime.now(),
        description: 'مقدم أتعاب',
      );

      expect(financial.remainingAmount, 10000.0);
    });
  });
}
