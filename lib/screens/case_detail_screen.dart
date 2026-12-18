import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/case_model.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import '../widgets/status_badge.dart';

class CaseDetailScreen extends StatelessWidget {
  final CaseModel caseModel;

  const CaseDetailScreen({super.key, required this.caseModel});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final sessions = provider.sessions.where((s) => s.caseId == caseModel.id).toList();
    final financials = provider.financials.where((f) => f.caseId == caseModel.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('تفاصيل القضية ${caseModel.caseNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever_rounded, color: AppTheme.dangerRed),
            onPressed: () {
              provider.deleteCase(caseModel.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف القضية وما يتعلق بها')),
              );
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
              WatermarkContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(caseModel.caseType, style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                        StatusBadge(status: caseModel.status, type: 'case'),
                      ],
                    ),
                    const Divider(color: Color(0x44C59B27), height: 20),
                    Text('رقم الدعوى: ${caseModel.caseNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('المحكمة: ${caseModel.courtName} (${caseModel.circleNumber})'),
                    const SizedBox(height: 6),
                    Text('الموكل: ${caseModel.clientName}'),
                    const SizedBox(height: 6),
                    Text('الخصم: ${caseModel.opponentName}'),
                    if (caseModel.notes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text('ملاحظات: ${caseModel.notes}', style: TextStyle(color: AppTheme.textMuted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('التسلسل الزمني للجلسات والقرارات', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              sessions.isEmpty
                  ? const Text('لا توجد جلسات مسجلة لهذه القضية.', style: TextStyle(color: AppTheme.textMuted))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sessions.length,
                      itemBuilder: (context, index) {
                        final s = sessions[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${s.sessionDate.year}-${s.sessionDate.month}-${s.sessionDate.day}', style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                                  StatusBadge(status: s.isCompleted ? 'مكتمل' : 'قيد الانتظار', type: 'deadline'),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('الطلبات والمهام: ${s.requiredAction}'),
                              if (s.decision.isNotEmpty) Text('القرار القضائي: ${s.decision}', style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        );
                      },
                    ),
              const SizedBox(height: 20),
              Text('المرفقات والملاحظات المالية', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              financials.isEmpty
                  ? const Text('لا توجد معاملات مالية مسجلة.', style: TextStyle(color: AppTheme.textMuted))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: financials.length,
                      itemBuilder: (context, index) {
                        final f = financials[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.description, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('المدفوع: ${f.paidAmount} ج.م من إجمالي ${f.totalAmount} ج.م', style: const TextStyle(color: Colors.greenAccent)),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
