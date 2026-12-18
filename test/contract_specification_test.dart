import 'package:flutter_test/flutter_test.dart';
import 'package:lawyer_agenda/models/contract_specification.dart';

void main() {
  group('Contract Specification Test', () {
    test('JSON Schema and Summary are defined and contain all 6 entities', () {
      final schema = ContractSpecification.jsonSchemaAndSummary;
      final summary = ContractSpecification.getSummaryText();

      expect(schema.contains('Client'), true);
      expect(schema.contains('Case'), true);
      expect(schema.contains('Hearing'), true);
      expect(schema.contains('Deadline'), true);
      expect(schema.contains('Task'), true);
      expect(schema.contains('AuditEntry'), true);
      expect(summary.isNotEmpty, true);
    });
  });
}
