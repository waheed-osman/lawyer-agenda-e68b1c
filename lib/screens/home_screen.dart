import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import 'session_form_screen.dart';
import 'case_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final today = DateTime.now();
    final todayString = intl.DateFormat('yyyy-MM-dd').format(today);

    final todaySessions = provider.sessions.where((s) {
      return intl.DateFormat('yyyy-MM-dd').format(s.sessionDate) == todayString;
    }).toList();

    final totalClients = provider.clients.length;
    final activeCases = provider.cases.where((c) => c.status == 'متداولة').length;

    double totalRevenue = 0;
    double totalRemaining = 0;
    for (var f in provider.financials) {
      totalRevenue += f.paidAmount;
      totalRemaining += f.remainingAmount;
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Header Card (Journal style with gold filigree vibe)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(color: AppTheme.primaryGold, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -10,
                      left: -10,
                      child: Opacity(
                        opacity: 0.08,
                        child: Icon(Icons.gavel_rounded, size: 120, color: AppTheme.primaryGold),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              provider.lawyerName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppTheme.primaryGold),
                              ),
                              child: Text(
                                intl.DateFormat('EEEE, d MMMM yyyy', 'ar').format(today),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.onHero,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          provider.officeName,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Color(0x44C59B27)),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildHeroStatChip('جلسات اليوم', '${todaySessions.length}', Icons.event_available_rounded),
                            _buildHeroStatChip('قضايا متداولة', '$activeCases', Icons.folder_shared_rounded),
                            _buildHeroStatChip('إجمالي الموكلين', '$totalClients', Icons.people_rounded),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Section Title: Sessions Today
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'جلسات اليوم العاجلة',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SessionFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_rounded, color: AppTheme.primaryGold),
                    label: const Text('إضافة جلسة', style: TextStyle(color: AppTheme.primaryGold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              todaySessions.isEmpty
                  ? WatermarkContainer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_busy_rounded, size: 54, color: AppTheme.textMuted),
                              const SizedBox(height: 12),
                              Text(
                                'لا توجد جلسات مسجلة اليوم. استمتع بيومك!',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: todaySessions.length,
                      itemBuilder: (context, index) {
                        final session = todaySessions[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondarySteel.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      session.courtName,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      session.isCompleted ? 'تمت' : 'قيد الانتظار',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: session.isCompleted ? Colors.greenAccent : AppTheme.primaryGold,
                                      ),
                                    ),
                                    backgroundColor: session.isCompleted
                                        ? Colors.green.withValues(alpha: 0.2)
                                        : AppTheme.primaryGold.withValues(alpha: 0.15),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'دعوى رقم: ${session.caseNumber}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryGold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('الموكل: ${session.clientName}'),
                              const SizedBox(height: 4),
                              Text(
                                'الطلبات: ${session.requiredAction}',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                              ),
                              const SizedBox(height: 12),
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
                                        MaterialPageRoute(
                                          builder: (_) => CaseDetailScreen(caseModel: caseObj),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.folder_open_rounded, size: 16, color: AppTheme.primaryGold),
                                    label: const Text('فتح القضية', style: TextStyle(color: AppTheme.primaryGold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),

              const SizedBox(height: 24),

              // Financial Overview Card
              Text('الملخص المالي السريع', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              WatermarkContainer(
                backgroundColor: AppTheme.mahoganySurface,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إجمالي المحصيل المقبوضة:'),
                        Text(
                          '${totalRevenue.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: Color(0x44C59B27)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الأتعاب والمبالغ المتبقية:'),
                        Text(
                          '${totalRemaining.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(
                            color: AppTheme.accentRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStatChip(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryGold, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.onHero,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
