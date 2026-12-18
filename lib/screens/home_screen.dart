import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../ai/gemini_service.dart';
import '../widgets/watermark_container.dart';
import 'ai_settings_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _promptController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  bool _isLoadingAi = false;
  String? _attachedFileName;
  String? _attachedFileText;
  
  final List<Map<String, String>> _chatHistory = []; // {role: 'user'/'ai', text: '...'}

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openAiSettings() {
    showDialog(
      context: context,
      builder: (_) => const AiSettingsDialog(),
    );
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true,
      );
      if (result != null && result.files.single.bytes != null) {
        final file = result.files.single;
        setState(() {
          _attachedFileName = file.name;
          // Decode file bytes to string if text/pdf/doc or mock textual summary
          try {
            _attachedFileText = String.fromCharCodes(file.bytes!);
          } catch (_) {
            _attachedFileText = 'مستند مرفق: ${file.name} (حجم ${file.size} بايت)';
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم إرفاق المستند: ${file.name}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في إرفاق الملف: $e')),
      );
    }
  }

  Future<void> _submitPrompt([String? explicitPrompt]) async {
    final query = explicitPrompt ?? _promptController.text.trim();
    if (query.isEmpty && _attachedFileText == null) return;

    final provider = Provider.of<AppProvider>(context, listen: false);
    final settings = provider.aiSettings;

    if (settings.apiKey.isEmpty) {
      _openAiSettings();
      return;
    }

    String fullPrompt = query;
    if (_attachedFileText != null) {
      fullPrompt = 'محتوى المستند المرفق (${_attachedFileName ?? 'ملف'}):\n$_attachedFileText\n\nالسؤال/الطلب: $query';
    }

    setState(() {
      _chatHistory.add({'role': 'user', 'text': query.isNotEmpty ? query : 'تحليل المستند المرفق: $_attachedFileName'});
      _promptController.clear();
      _attachedFileName = null;
      _attachedFileText = null;
      _isLoadingAi = true;
    });

    try {
      final responseText = await GeminiService.callGemini(
        settings: settings,
        prompt: fullPrompt,
      );

      setState(() {
        _chatHistory.add({'role': 'ai', 'text': responseText});
        _isLoadingAi = false;
      });
    } catch (e) {
      setState(() {
        _chatHistory.add({'role': 'ai', 'text': 'خطأ: $e'});
        _isLoadingAi = false;
      });
    }

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.primaryGold),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('المساعد القانوني الذكي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: AppTheme.primaryGold),
            tooltip: 'إعدادات المساعد الذكي',
            onPressed: _openAiSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Warning Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.warningOrange.withValues(alpha: 0.15),
              child: Row(
                children: const [
                  Icon(Icons.warning_amber_rounded, color: AppTheme.warningOrange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'أداة مساعدة قد تخطئ. راجع أي مادة قانونية أو حكم قبل الاعتماد عليه.',
                      style: TextStyle(fontSize: 12, color: AppTheme.warningOrange, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Header
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryGold, size: 28),
                        SizedBox(width: 8),
                        Text(
                          'كيف أأسأعدك اليوم؟',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'أرفق مستندًا أو مذكرة أو قضية بزر المشبك، أو اكتب سؤالك مباشرة.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    // Suggested Task Buttons (Horizontal Cards)
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildSuggestionCard('لخّص هذا المستند في نقاط'),
                          _buildSuggestionCard('حلّل الموقف القانوني للقضية'),
                          _buildSuggestionCard('اقترح أوجه الدفاع والدفوع المناسبة'),
                          _buildSuggestionCard('استخرج الوقائع والمواعيد والمدد المهمة'),
                          _buildSuggestionCard('راجع الصياغة وحسّنها لغويًا وقانونيًا'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Chat History List
                    if (_chatHistory.isEmpty) ...[
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'ابدأ المحادثة باختيار أحد الأوامر أعلاه أو كتابة استشارتك القانونية في الأسفل.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ),
                      ),
                    ] else ...[
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _chatHistory.length,
                        itemBuilder: (context, index) {
                          final chat = _chatHistory[index];
                          final isUser = chat['role'] == 'user';
                          return WatermarkContainer(
                            margin: const EdgeInsets.only(bottom: 12),
                            backgroundColor: isUser ? AppTheme.mahoganySurface : AppTheme.mahoganyCard,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isUser ? Icons.person_rounded : Icons.auto_awesome_rounded,
                                      color: isUser ? AppTheme.onHero : AppTheme.primaryGold,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isUser ? 'أنت' : 'المساعد القانوني الذكي',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isUser ? AppTheme.onHero : AppTheme.primaryGold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(color: Color(0x33C59B27), height: 16),
                                Text(
                                  chat['text'] ?? '',
                                  style: const TextStyle(fontSize: 15, height: 1.4),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],

                    if (_isLoadingAi) ...[
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(color: AppTheme.primaryGold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Attached File Indicator
            if (_attachedFileName != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: AppTheme.primaryGold.withValues(alpha: 0.2),
                child: Row(
                  children: [
                    const Icon(Icons.attach_file_rounded, size: 16, color: AppTheme.primaryGold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'مرفق: $_attachedFileName',
                        style: const TextStyle(fontSize: 13, color: AppTheme.primaryGold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 16, color: AppTheme.textMuted),
                      onPressed: () => setState(() {
                        _attachedFileName = null;
                        _attachedFileText = null;
                      }),
                    ),
                  ],
                ),
              ),
            ],

            // Input Bar at the Bottom
            Container(
              padding: const EdgeInsets.all(12),
              color: AppTheme.mahoganyCard,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file_rounded, color: AppTheme.primaryGold),
                    tooltip: 'إرفاق مستند',
                    onPressed: _pickDocument,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _promptController,
                      maxLines: 4,
                      minLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'اكتب سؤالك او الصق نصا...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: AppTheme.textMuted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryGold,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_upward_rounded, color: AppTheme.mahoganyDark),
                      onPressed: () => _submitPrompt(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionCard(String text) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: ActionChip(
        backgroundColor: AppTheme.mahoganyCard,
        side: const BorderSide(color: Color(0x44C59B27)),
        label: Text(text, style: const TextStyle(color: AppTheme.onHero, fontSize: 13)),
        onPressed: () => _submitPrompt(text),
      ),
    );
  }
}
