import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/watermark_container.dart';
import 'client_detail_screen.dart';
import 'client_form_screen.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final clients = provider.clients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('دليل الموكلين والوكلاء'),
      ),
      body: SafeArea(
        child: clients.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline_rounded, size: 72, color: AppTheme.textMuted),
                    const SizedBox(height: 16),
                    Text(
                      'لا يوجد موكلين مسجلين',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 18),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                itemCount: clients.length,
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClientDetailScreen(client: client),
                        ),
                      );
                    },
                    child: WatermarkContainer(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGold.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_rounded, color: AppTheme.primaryGold),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'هاتف: ${client.phone}',
                                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                                ),
                                if (client.address.isNotEmpty)
                                  Text(
                                    'العنوان: ${client.address}',
                                    style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.primaryGold),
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
            MaterialPageRoute(builder: (_) => const ClientFormScreen()),
          );
        },
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('موكل جديد'),
      ),
    );
  }
}
