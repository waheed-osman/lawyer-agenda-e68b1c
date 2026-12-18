import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/case_model.dart';
import '../models/client_model.dart';
import '../widgets/watermark_container.dart';
import '../widgets/status_badge.dart';
import 'session_form_screen.dart';
import 'case_detail_screen.dart';
import 'case_form_screen.dart';
import 'client_detail_screen.dart';
import 'client_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final today = DateTime.now();
    final todayString = intl.DateFormat('yyyy-MM-dd').format(today);

    // Filter sessions for today
    final todaySessions = provider.sessions.where((s) {
      return intl.DateFormat('yyyy-MM-dd').format(s.sessionDate) == todayString;
    }).toList();

    // Critical hearings or upcoming urgent items
    final urgentSessions = provider.sessions.where((s) {
      return s.sessionDate.isAfter(today) && s.sessionDate.difference(today).inDays <= 3;
    }).toList();

    final totalClients = provider.clients.length;
    final activeCases = provider.cases.where((c) => c.status == 'متداولة').length;

    // Search filtering across cases and clients
    final searchResultsCases = _searchQuery.isEmpty
        ? <CaseModel>[]
        : provider.cases.where((c) =>
            c.caseNumber.contains(_searchQuery) ||
            c.clientName.contains(_searchQuery) ||
            c.courtName.contains(_searchQuery) ||
            c.opponentName.contains(_searchQuery)).toList();

    final searchResultsClients = _searchQuery.isEmpty
        ? <ClientModel>[]
        : provider.clients.where((cl) =>
            cl.name.contains(_searchQuery) ||
            cl.phone.contains(_searchQuery) ||
            cl.nationalId.contains(_searchQuery)).toList();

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

              const SizedBox(height: 20),

              // Quick Global Search Bar
              TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'بحث سريع (برقم الدعوى، اسم الموكل، أو المحكمة)...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryGold),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.mahoganyCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    borderSide: const BorderSide(color: Color(0x44C59B27)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    borderSide: const BorderSide(color: Color(0x44C59B27)),
                  ),
                ),
              ),

              if (_searchQuery.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('نتائج البحث عن: "$_searchQuery"', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                if (searchResultsCases.isEmpty && searchResultsClients.isEmpty)
                  const WatermarkContainer(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: Text('لا توجد نتائج مطابقة لبحثك.', style: TextStyle(color: AppTheme.textMuted))),
                    ),
                  )
                else ...[
                  if (searchResultsCases.isNotEmpty) ...[
                    const Text('القضايا المطابقة:', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: searchResultsCases.length,
                      itemBuilder: (context, index) {
                        final c = searchResultsCases[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(c.caseNumber, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                            subtitle: Text('الموكل: ${c.clientName} | المحكمة: ${c.courtName}'),
                            trailing: StatusBadge(status: c.status, type: 'case'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => CaseDetailScreen(caseModel: c)),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ],
                  if (searchResultsClients.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Text('الموكلون المطابقون:', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: searchResultsClients.length,
                      itemBuilder: (context, index) {
                        final cl = searchResultsClients[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(cl.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                            subtitle: Text('هاتف: ${cl.phone}'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ClientDetailScreen(client: cl)),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ],

              const SizedBox(height: 24),

              // ==========================================
              // SECTION 1: القضايا (Cases Section with Add Button)
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.folder_shared_rounded, color: AppTheme.primaryGold, size: 22),
                      const SizedBox(width: 8),
                      Text('قسم القضايا', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CaseFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('إضافة قضية', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              provider.cases.isEmpty
                  ? const WatermarkContainer(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('لا توجد قضايا مسجلة.', style: TextStyle(color: AppTheme.textMuted))),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.cases.length > 3 ? 3 : provider.cases.length, // Show latest 3 cases in quick view
                      itemBuilder: (context, index) {
                        final c = provider.cases[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(c.caseNumber, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                            subtitle: Text('الموكل: ${c.clientName} | المحكمة: ${c.courtName}'),
                            trailing: StatusBadge(status: c.status, type: 'case'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => CaseDetailScreen(caseModel: c)),
                              );
                            },
                          ),
                        );
                      },
                    ),

              const SizedBox(height: 24),

              // ==========================================
              // SECTION 2: الموكلون (Clients Section with Add Button)
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.people_rounded, color: AppTheme.primaryGold, size: 22),
                      const SizedBox(width: 8),
                      Text('قسم الموكلون', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ClientFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.person_add_rounded, size: 18),
                    label: const Text('إضافة موكل', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              provider.clients.isEmpty
                  ? const WatermarkContainer(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('لا يوجد موكلون مسجلون.', style: TextStyle(color: AppTheme.textMuted))),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.clients.length > 3 ? 3 : provider.clients.length, // Show latest 3 clients in quick view
                      itemBuilder: (context, index) {
                        final cl = provider.clients[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              backgroundColor: Color(0x33C59B27),
                              child: Icon(Icons.person_rounded, color: AppTheme.primaryGold),
                            ),
                            title: Text(cl.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                            subtitle: Text('هاتف: ${cl.phone}'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ClientDetailScreen(client: cl)),
                              );
                            },
                          ),
                        );
                      },
                    ),

              const SizedBox(height: 24),

              // Section Title: Sessions Today
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'لوحة اليوم: الجلسات العاجلة',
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
                                  StatusBadge(
                                    status: session.isCompleted ? 'مكتمل' : 'حرجة',
                                    type: session.isCompleted ? 'deadline' : 'hearing',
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

              if (urgentSessions.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('المواعيد والمحطات الحرجة القادمة (${urgentSessions.length})', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: urgentSessions.length,
                  itemBuilder: (context, index) {
                    final us = urgentSessions[index];
                    return WatermarkContainer(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('جلسة قادمة: ${us.caseNumber}', style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                        subtitle: Text('الموعد: ${intl.DateFormat('yyyy-MM-dd').format(us.sessionDate)} - ${us.courtName}'),
                        trailing: const StatusBadge(status: 'عاجلة', type: 'hearing'),
                      ),
                    );
                  },
                ),
              ],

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
                            color: AppTheme.dangerRed,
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

