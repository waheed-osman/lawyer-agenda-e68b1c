import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import 'case_detail_screen.dart';
import 'case_form_screen.dart';

class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final cases = provider.cases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل القضايا والدعاوى'),
      ),
      body: SafeArea(
        child: cases.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open_rounded, size: 72, color: AppTheme.textMuted),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد قضايا مسجلة في المكتب',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 18),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                itemCount: cases.length,
                itemBuilder: (context, index) {
                  final caseObj = cases[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CaseDetailScreen(caseModel: caseObj),
                        ),
                      );
                    },
                    child: WatermarkContainer(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryGold.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  caseObj.caseType,
                                  style: const TextStyle(fontSize: 11, color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                caseObj.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: caseObj.status == 'متداولة' ? Colors.greenAccent : AppTheme.textMuted,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            caseObj.caseNumber,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('المحكمة: ${caseObj.courtName} - ${caseObj.circleNumber}'),
                          const SizedBox(height: 4),
                          Text('الموكل: ${caseObj.clientName}'),
                          const SizedBox(height: 4),
                          Text(
                            'الخصم: ${caseObj.opponentName}',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CaseFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('قضية جديدة'),
      ),
    );
  }
}
