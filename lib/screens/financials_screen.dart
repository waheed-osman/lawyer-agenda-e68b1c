import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import 'financial_form_screen.dart';

class FinancialsScreen extends StatelessWidget {
  const FinancialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final financials = provider.financials;

    double totalPaid = 0;
    double totalRemaining = 0;
    for (var f in financials) {
      totalPaid += f.paidAmount;
      totalRemaining += f.remainingAmount;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحسابات والماليات'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WatermarkContainer(
                backgroundColor: AppTheme.mahoganySurface,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('إجمالي المقبوضات', style: TextStyle(color: AppTheme.textMuted)),
                        const SizedBox(height: 6),
                        Text(
                          '${totalPaid.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(height: 40, width: 1, color: const Color(0x44C59B27)),
                    Column(
                      children: [
                        const Text('المتبقي للتحصيل', style: TextStyle(color: AppTheme.textMuted)),
                        const SizedBox(height: 6),
                        Text(
                          '${totalRemaining.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(color: AppTheme.accentRed, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('سجل الدفعات والأتعاب', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              financials.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text('لا توجد معاملات مالية مسجلة', style: TextStyle(color: AppTheme.textMuted)),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: financials.length,
                      itemBuilder: (context, index) {
                        final f = financials[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(f.clientName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.accentRed, size: 20),
                                    onPressed: () {
                                      provider.deleteFinancial(f.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('تم حذف المعاملة المالية')),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              Text('دعوى رقم: ${f.caseNumber}', style: const TextStyle(fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(f.description, style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                              const Divider(color: Color(0x33C59B27)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('المسدد: ${f.paidAmount} ج.م', style: const TextStyle(color: Colors.greenAccent)),
                                  Text('المتبقي: ${f.remainingAmount} ج.م', style: const TextStyle(color: AppTheme.accentRed)),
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
            MaterialPageRoute(builder: (_) => const FinancialFormScreen()),
          );
        },
        icon: const Icon(Icons.attach_money_rounded),
        label: const Text('تسجيل دفعة أتعاب'),
      ),
    );
  }
}
