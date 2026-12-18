import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/client_model.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import '../widgets/status_badge.dart';

class ClientDetailScreen extends StatelessWidget {
  final ClientModel client;

  const ClientDetailScreen({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final clientCases = provider.cases.where((c) => c.clientId == client.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(client.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed),
            onPressed: () {
              provider.deleteClient(client.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف الموكل بنجاح')),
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
                    const Text('بيانات الموكل', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                    const Divider(color: Color(0x44C59B27)),
                    Text('رقم الهاتف: ${client.phone}', style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('الرقم القومي: ${client.nationalId.isEmpty ? 'غير مسجل' : client.nationalId}', style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('العنوان: ${client.address.isEmpty ? 'غير مسجل' : client.address}', style: const TextStyle(fontSize: 16)),
                    if (client.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('ملاحظات: ${client.notes}', style: TextStyle(color: AppTheme.textMuted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('قضايا الموكل (${clientCases.length})', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              clientCases.isEmpty
                  ? const Text('لا توجد قضايا مسجلة لهذا الموكل', style: TextStyle(color: AppTheme.textMuted))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: clientCases.length,
                      itemBuilder: (context, index) {
                        final c = clientCases[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(c.caseNumber, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                                  StatusBadge(status: c.status, type: 'case'),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('المحكمة: ${c.courtName}'),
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
