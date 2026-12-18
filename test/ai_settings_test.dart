import 'package:flutter_test/flutter_test.dart';
import 'package:lawyer_agenda/ai/ai_settings.dart';
import 'package:lawyer_agenda/ai/gemini_service.dart';

void main() {
  group('AiSettings and Redaction Tests', () {
    test('AiSettings serialization', () {
      final settings = AiSettings(
        apiKey: 'test_key_123',
        modelName: 'gemini-pro',
        redactData: true,
      );

      final json = settings.toJson();
      expect(json['apiKey'], 'test_key_123');
      expect(json['modelName'], 'gemini-pro');
      expect(json['redactData'], true);

      final restored = AiSettings.fromJson(json);
      expect(restored.apiKey, settings.apiKey);
      expect(restored.modelName, settings.modelName);
      expect(restored.redactData, settings.redactData);
    });

    test('Personal data redaction test', () {
      const sampleText = 'الموكل أحمد رقم قومي 30101010101234 وهاتفه 01012345678 وبريده test@law.com';
      final redacted = GeminiService.redactPersonalData(sampleText);

      expect(redacted.contains('30101010101234'), false);
      expect(redacted.contains('01012345678'), false);
      expect(redacted.contains('test@law.com'), false);
      expect(redacted.contains('[رقم قومي محجوب]'), true);
      expect(redacted.contains('[هاتف محجوب]'), true);
      expect(redacted.contains('[بريد محجوب]'), true);
    });
  });
}
