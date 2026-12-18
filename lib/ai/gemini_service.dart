import 'dart:convert';
import 'package:http/http.dart' as http;
import 'ai_settings.dart';

class GeminiService {
  static String redactPersonalData(String text) {
    String redacted = text;
    // Redact Egyptian National ID (14 digits)
    redacted = redacted.replaceAll(RegExp(r'\b\d{14}\b'), '[رقم قومي محجوب]');
    // Redact Phone numbers
    redacted = redacted.replaceAll(RegExp(r'\b01[0125]\d{8}\b'), '[هاتف محجوب]');
    // Redact Emails
    redacted = redacted.replaceAll(RegExp(r'\b[\w\.-]+@[\w\.-]+\.\w+\b'), '[بريد محجوب]');
    return redacted;
  }

  static Future<String> callGemini({
    required AiSettings settings,
    required String prompt,
  }) async {
    final key = settings.apiKey.trim();
    if (key.isEmpty) {
      throw Exception('مفتاح API غير متوفر. الرجاء إدخال المفتاح في إعدادات المساعد الذكي.');
    }

    final finalPrompt = settings.redactData ? redactPersonalData(prompt) : prompt;
    final model = settings.modelName.isEmpty ? 'gemini-flash-latest' : settings.modelName;

    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$key');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': finalPrompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'] as Map<String, dynamic>?;
          final parts = content?['parts'] as List<dynamic>?;
          if (parts != null && parts.isNotEmpty) {
            return parts[0]['text'] as String? ?? 'لا يوجد رد من النموذج.';
          }
        }
        return 'استجابة فارغة من خادم الذكاء الاصطناعي.';
      } else {
        final errBody = jsonDecode(response.body);
        final errMsg = errBody['error']?['message'] ?? response.reasonPhrase;
        throw Exception('خطأ من Google Gemini: $errMsg');
      }
    } catch (e) {
      throw Exception('فشل الاتصال بالذكاء الاصطناعي: $e');
    }
  }

  static Future<bool> testConnection(AiSettings settings) async {
    try {
      await callGemini(
        settings: settings,
        prompt: 'اختبار الاتصال للنظام القانوني. أجب بكلمة "جاهز".',
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
