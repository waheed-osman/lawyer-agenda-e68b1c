import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_theme.dart';
import '../ai/ai_settings.dart';
import '../ai/gemini_service.dart';
import '../providers/app_provider.dart';

class AiSettingsDialog extends StatefulWidget {
  const AiSettingsDialog({super.key});

  @override
  State<AiSettingsDialog> createState() => _AiSettingsDialogState();
}

class _AiSettingsDialogState extends State<AiSettingsDialog> {
  late TextEditingController _apiKeyController;
  late TextEditingController _modelController;
  bool _obscureKey = true;
  bool _redactData = true;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _apiKeyController = TextEditingController(text: provider.aiSettings.apiKey);
    _modelController = TextEditingController(text: provider.aiSettings.modelName);
    _redactData = provider.aiSettings.redactData;
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _openApiKeyPage() async {
    final uri = Uri.parse('https://aistudio.google.com/app/apikey');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح رابط صفحة المفتاح')),
        );
      }
    }
  }

  Future<void> _testConnection() async {
    setState(() => _isTesting = true);
    final tempSettings = AiSettings(
      apiKey: _apiKeyController.text.trim(),
      modelName: _modelController.text.trim().isEmpty ? 'gemini-1.5-flash' : _modelController.text.trim(),
      redactData: _redactData,
    );

    final success = await GeminiService.testConnection(tempSettings);
    setState(() => _isTesting = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'تم اختبار الاتصال بنجاح! المفتاح صالح.' : 'فشل الاتصال. تحقق من صحة المفتاح أو النموذج.'),
          backgroundColor: success ? AppTheme.successGreen : AppTheme.dangerRed,
        ),
      );
    }
  }

  void _showModelsList() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.mahoganySurface,
        title: const Text('الموديلات المتاحة لـ Gemini', style: TextStyle(color: AppTheme.primaryGold)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• gemini-1.5-flash (موصى به، سريع ومجاني للاستخدام الشخصي)'),
            SizedBox(height: 8),
            Text('• gemini-1.5-pro (للمهام القانونية المعقدة والتحليل العميق)'),
            SizedBox(height: 8),
            Text('• gemini-2.5-flash (أداء فائق مع النصوص الكبيرة والمستندات)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق', style: TextStyle(color: AppTheme.primaryGold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);

    return Dialog(
      backgroundColor: AppTheme.mahoganySurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'إعدادات المساعد الذكي',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: Color(0x44C59B27)),
              const SizedBox(height: 8),
              const Text('إعدادات الذكاء الاصطناعي (انسخ والصق مفتاحك ونموذجك المفضّل):', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onHero)),
              const SizedBox(height: 4),
              const Text('يمكنك ترك خانة المفتاح والنموذج فارغة ثم نسخهما ولصقهما بكل سهولة.'),
              const SizedBox(height: 8),
              InkWell(
                onTap: _openApiKeyPage,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.open_in_new_rounded, size: 16, color: AppTheme.primaryGold),
                    SizedBox(width: 6),
                    Text('فتح صفحة مفتاح Google AI Studio', style: TextStyle(color: AppTheme.primaryGold, decoration: TextDecoration.underline)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _apiKeyController,
                obscureText: _obscureKey,
                decoration: InputDecoration(
                  labelText: 'مفتاح Gemini API (اتركه فارغاً أو الصق المفتاح هنا)',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureKey ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: AppTheme.textMuted),
                    onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text('يُحفظ محلياً على هذا الجهاز فقط', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              const SizedBox(height: 16),
              TextField(
                controller: _modelController,
                decoration: const InputDecoration(
                  labelText: 'اسم النموذج (مثال: gemini-1.5-flash)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 4),
              const Text('اتركه فارغاً للاستخدام الافتراضي (gemini-1.5-flash)', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('حجب البيانات الشخصية قبل الإرسال', style: TextStyle(fontSize: 14)),
                subtitle: const Text('(الأرقام القومية والهواتف والبريد وأسماء الموكلين والخصوم المسجلة)', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                value: _redactData,
                activeColor: AppTheme.primaryGold,
                onChanged: (val) => setState(() => _redactData = val),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _showModelsList,
                    child: const Text('الموديلات المتاحة', style: TextStyle(color: AppTheme.primaryGold)),
                  ),
                  TextButton(
                    onPressed: _isTesting ? null : _testConnection,
                    child: Text(_isTesting ? 'جاري الاختبار...' : 'اختبار الاتصال', style: const TextStyle(color: AppTheme.primaryGold)),
                  ),
                  TextButton(
                    onPressed: () async {
                      await provider.deleteAiApiKey();
                      _apiKeyController.clear();
                      _modelController.clear();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تفريغ وحذف المفتاح والنموذج')),
                        );
                      }
                    },
                    child: const Text('مسح البيانات', style: TextStyle(color: AppTheme.dangerRed)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إغلاق', style: TextStyle(color: AppTheme.textMuted)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                    ),
                    onPressed: () {
                      final updated = AiSettings(
                        apiKey: _apiKeyController.text.trim(),
                        modelName: _modelController.text.trim(),
                        redactData: _redactData,
                      );
                      provider.updateAiSettings(updated);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم حفظ إعدادات المساعد الذكي بنجاح')),
                      );
                    },
                    child: const Text('حفظ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
