import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import '../widgets/status_badge.dart';
import 'session_form_screen.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final sessions = provider.sessions;

    // Sort sessions by date ascending
    sessions.sort((a, b) => a.sessionDate.compareTo(b.sessionDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('أجندة الجلسات القانونية'),
      ),
      body: SafeArea(
        child: sessions.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_note_rounded, size: 72, color: AppTheme.textMuted),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد جلسات مسجلة حالياً',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 18),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  final formattedDate = intl.DateFormat('EEEE, d MMMM yyyy', 'ar').format(session.sessionDate);

                  return WatermarkContainer(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.primaryGold),
                                const SizedBox(width: 8),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryGold,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed, size: 20),
                              onPressed: () {
                                provider.deleteSession(session.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تم حذف الجلسة بنجاح')),
                                );
                              },
                            ),
                          ],
                        ),
                        const Divider(color: Color(0x33C59B27)),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'دعوى رقم: ${session.caseNumber}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const StatusBadge(status: 'عادية', type: 'hearing'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('المحكمة: ${session.courtName}'),
                        Text('الموكل: ${session.clientName}'),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.secondarySteel.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الطلبات: ${session.requiredAction}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              if (session.decision.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'القرار: ${session.decision}',
                                  style: const TextStyle(fontSize: 13, color: AppTheme.primaryGold),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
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
        label: const Text('جلسة جديدة'),
      ),
    );
  }
}
