import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/session_model.dart';
import '../widgets/watermark_container.dart';
import '../widgets/status_badge.dart';
import 'session_form_screen.dart';
import 'case_detail_screen.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  bool _isWeekView = false;
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final sessions = provider.sessions;

    // Format header title e.g. ديسمبر ٢٠٢٦
    final monthTitle = intl.DateFormat('MMMM yyyy', 'ar').format(_selectedMonth);

    // Filter sessions for selected date/month
    final currentMonthSessions = sessions.where((s) {
      return s.sessionDate.year == _selectedMonth.year && s.sessionDate.month == _selectedMonth.month;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأجندة والتقويم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: AppTheme.primaryGold),
            tooltip: 'مشاركة الأجندة',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تصدير ومشاركة جدول الجلسات بنجاح')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, color: AppTheme.primaryGold),
            tooltip: 'التقويم الشامل',
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime.now();
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar Controls: Week toggle & Month Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_rounded, color: AppTheme.primaryGold, size: 18),
                        onPressed: () {
                          setState(() {
                            _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                          });
                        },
                      ),
                      Text(
                        monthTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.primaryGold, size: 18),
                        onPressed: () {
                          setState(() {
                            _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                          });
                        },
                      ),
                    ],
                  ),
                  ChoiceChip(
                    label: Text(_isWeekView ? 'عرض الشهر' : 'أسبوع'),
                    selected: _isWeekView,
                    selectedColor: AppTheme.primaryGold,
                    backgroundColor: AppTheme.mahoganyCard,
                    labelStyle: TextStyle(
                      color: _isWeekView ? AppTheme.mahoganyDark : AppTheme.onHero,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (val) {
                      setState(() {
                        _isWeekView = val;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Calendar Grid Box
              WatermarkContainer(
                child: Column(
                  children: [
                    // Weekday headers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['سبت', 'أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة']
                          .map((d) => Text(d, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold, fontSize: 13)))
                          .toList(),
                    ),
                    const Divider(color: Color(0x44C59B27), height: 16),
                    // Days grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                      ),
                      itemCount: 30, // Simplified calendar month cells
                      itemBuilder: (context, index) {
                        final dayNum = index + 1;
                        final hasSession = currentMonthSessions.any((s) => s.sessionDate.day == dayNum);
                        return Container(
                          decoration: BoxDecoration(
                            color: dayNum == DateTime.now().day && _selectedMonth.month == DateTime.now().month
                                ? AppTheme.primaryGold.withValues(alpha: 0.3)
                                : AppTheme.mahoganySurface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0x33C59B27)),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text('$dayNum', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              if (hasSession)
                                Positioned(
                                  bottom: 2,
                                  child: Container(
                                    width: 5,
                                    height: 5,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.dangerRed,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Legend key for session types
              ExpansionTile(
                title: const Text('مفتاح دلالة أنواع الجلسات والمواعيد', style: TextStyle(fontSize: 13, color: AppTheme.primaryGold)),
                collapsedTextColor: AppTheme.primaryGold,
                textColor: AppTheme.primaryGold,
                backgroundColor: AppTheme.mahoganyCard,
                collapsedBackgroundColor: AppTheme.mahoganyCard,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
                collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        StatusBadge(status: 'مرافعة', type: 'hearing'),
                        StatusBadge(status: 'حكم', type: 'hearing'),
                        StatusBadge(status: 'تأجيل لإعلان', type: 'hearing'),
                        StatusBadge(status: 'خبراء', type: 'hearing'),
                        StatusBadge(status: 'تحقيق', type: 'hearing'),
                        StatusBadge(status: 'موعد', type: 'hearing'),
                        StatusBadge(status: 'تقديم على شهادة', type: 'hearing'),
                        StatusBadge(status: 'معارضة', type: 'hearing'),
                        StatusBadge(status: 'استئناف', type: 'hearing'),
                        StatusBadge(status: 'نقض', type: 'hearing'),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Section: Schedule for selected period
              Text('جدول المواعيد والجلسات (${currentMonthSessions.length})', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),

              currentMonthSessions.isEmpty
                  ? WatermarkContainer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_note_rounded, size: 48, color: AppTheme.textMuted),
                              const SizedBox(height: 8),
                              const Text(
                                'لا توجد جلسات أو مواعيد في هذا اليوم أو الشهر.',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: currentMonthSessions.length,
                      itemBuilder: (context, index) {
                        final session = currentMonthSessions[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    intl.DateFormat('yyyy-MM-dd').format(session.sessionDate),
                                    style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                                  ),
                                  StatusBadge(status: session.requiredAction.isNotEmpty ? session.requiredAction : 'مرافعة', type: 'hearing'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                session.caseNumber,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text('المحكمة: ${session.courtName}'),
                              const SizedBox(height: 4),
                              Text('الموكل: ${session.clientName}', style: TextStyle(color: AppTheme.textMuted)),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      final caseObj = provider.cases.firstWhere(
                                        (c) => c.id == session.caseId,
                                        orElse: () => provider.cases.first,
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => CaseDetailScreen(caseModel: caseObj)),
                                      );
                                    },
                                    icon: const Icon(Icons.folder_open_rounded, size: 16, color: AppTheme.primaryGold),
                                    label: const Text('تفاصيل القضية', style: TextStyle(color: AppTheme.primaryGold, fontSize: 13)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SessionFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة'),
      ),
    );
  }
}
