import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/case_model.dart';
import '../models/client_model.dart';
import '../models/session_model.dart';
import '../models/financial_model.dart';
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

  void _showProfileEditDialog(BuildContext context, AppProvider provider) {
    final lawyerController = TextEditingController(text: provider.lawyerName);
    final officeController = TextEditingController(text: provider.officeName);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.mahoganySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تعديل بيانات المكتب والترويسة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lawyerController,
                decoration: const InputDecoration(
                  labelText: 'اسم المحامي (مثال: أستاذ / أحمد المحامي)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: officeController,
                decoration: const InputDecoration(
                  labelText: 'اسم المكتب (مثال: مكتب النقض والاستشارات القانونية)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إلغاء', style: TextStyle(color: AppTheme.textMuted)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                    ),
                    onPressed: () {
                      provider.updateProfile(lawyerController.text, officeController.text);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تحديث الترويسة بنجاح')),
                      );
                    },
                    child: const Text('حفظ التعديلات', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showFinancialEditDialog(BuildContext context, AppProvider provider) {
    double totalPaid = 0;
    double totalRemaining = 0;
    for (var f in provider.financials) {
      totalPaid += f.paidAmount;
      totalRemaining += f.remainingAmount;
    }

    final paidController = TextEditingController(text: totalPaid.toStringAsFixed(0));
    final remainingController = TextEditingController(text: totalRemaining.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.mahoganySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تعديل الملخص المالي السريع',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: paidController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'المحصل الإجمالي (ج.م)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: remainingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'المتبقي الإجمالي (ج.م)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إلغاء', style: TextStyle(color: AppTheme.textMuted)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                    ),
                    onPressed: () {
                      final newPaid = double.tryParse(paidController.text) ?? totalPaid;
                      final newRem = double.tryParse(remainingController.text) ?? totalRemaining;
                      
                      // Add a quick financial record to reflect the new totals
                      final diff = newPaid - totalPaid;
                      if (diff != 0 || provider.financials.isEmpty) {
                        provider.addFinancial(
                          FinancialModel(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            caseId: provider.cases.isNotEmpty ? provider.cases.first.id : 'c_general',
                            caseNumber: provider.cases.isNotEmpty ? provider.cases.first.caseNumber : 'تعديل مالي',
                            clientName: 'تسوية سريعة',
                            totalAmount: newPaid + newRem,
                            paidAmount: newPaid,
                            date: DateTime.now(),
                            description: 'تعديل يدوي للملخص المالي',
                          ),
                        );
                      }

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تحديث الملخص المالي بنجاح')),
                      );
                    },
                    child: const Text('حفظ التعديل', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showCaseEditBottomSheet(BuildContext context, AppProvider provider, CaseModel caseObj) {
    final caseNumberController = TextEditingController(text: caseObj.caseNumber);
    final courtController = TextEditingController(text: caseObj.courtName);
    final circleController = TextEditingController(text: caseObj.circleNumber);
    final opponentController = TextEditingController(text: caseObj.opponentName);
    final notesController = TextEditingController(text: caseObj.notes);
    String selectedStatus = caseObj.status;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.mahoganySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تعديل تفاصيل القضية: ${caseObj.caseNumber}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: caseNumberController,
                      decoration: const InputDecoration(labelText: 'رقم الدعوى', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: courtController,
                      decoration: const InputDecoration(labelText: 'اسم المحكمة', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: circleController,
                      decoration: const InputDecoration(labelText: 'رقم الدائرة', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: opponentController,
                      decoration: const InputDecoration(labelText: 'اسم الخصم', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      dropdownColor: AppTheme.mahoganyCard,
                      decoration: const InputDecoration(labelText: 'حالة القضية', border: OutlineInputBorder()),
                      items: ['متداولة', 'محكومة', 'معلقة', 'أرشيفية'].map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedStatus = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'ملاحظات قانونية', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('إلغاء', style: TextStyle(color: AppTheme.textMuted)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGold,
                            foregroundColor: AppTheme.mahoganyDark,
                          ),
                          onPressed: () {
                            final updated = CaseModel(
                              id: caseObj.id,
                              caseNumber: caseNumberController.text,
                              courtName: courtController.text,
                              circleNumber: circleController.text,
                              clientId: caseObj.clientId,
                              clientName: caseObj.clientName,
                              opponentName: opponentController.text,
                              caseType: caseObj.caseType,
                              status: selectedStatus,
                              notes: notesController.text,
                            );
                            provider.updateCase(updated);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم تحديث القضية بنجاح')),
                            );
                          },
                          child: const Text('حفظ التعديل', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
              // Hero Header Card (Journal style with quick edit button)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(color: AppTheme.primaryGold, width: 1.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -10,
                      left: -10,
                      child: Opacity(
                        opacity: 0.06,
                        child: Icon(Icons.gavel_rounded, size: 120, color: AppTheme.primaryGold),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                provider.lawyerName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryGold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_rounded, color: AppTheme.primaryGold, size: 20),
                              tooltip: 'تعديل الترويسة',
                              onPressed: () => _showProfileEditDialog(context, provider),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.primaryGold),
                              ),
                              child: Text(
                                intl.DateFormat('d MMMM yyyy', 'ar').format(today),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.onHero,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          provider.officeName,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: Color(0x44C59B27)),
                        const SizedBox(height: 8),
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

              const SizedBox(height: 16),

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
                    borderSide: const BorderSide(color: Color(0x44C59B27), width: 1.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    borderSide: const BorderSide(color: Color(0x44C59B27), width: 1.0),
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

              const SizedBox(height: 20),

              // ==========================================
              // SECTION 1: القضايا (Cases Section with Inline Edit & Add)
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.folder_shared_rounded, color: AppTheme.primaryGold, size: 20),
                      const SizedBox(width: 8),
                      Text('قسم القضايا الحالية', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CaseFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('إضافة قضية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                      itemCount: provider.cases.length,
                      itemBuilder: (context, index) {
                        final c = provider.cases[index];
                        return WatermarkContainer(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.caseNumber,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryGold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_rounded, color: AppTheme.primaryGold, size: 18),
                                    tooltip: 'تعديل القضية',
                                    onPressed: () => _showCaseEditBottomSheet(context, provider, c),
                                  ),
                                  StatusBadge(status: c.status, type: 'case'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('الموكل: ${c.clientName}'),
                              const SizedBox(height: 2),
                              Text('المحكمة: ${c.courtName} (${c.circleNumber})', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => CaseDetailScreen(caseModel: c)),
                                      );
                                    },
                                    icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppTheme.primaryGold),
                                    label: const Text('فتح القضية التفصيلية', style: TextStyle(color: AppTheme.primaryGold, fontSize: 13)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),

              const SizedBox(height: 20),

              // ==========================================
              // SECTION 2: الموكلون (Clients Section with Add Button)
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.people_rounded, color: AppTheme.primaryGold, size: 20),
                      const SizedBox(width: 8),
                      Text('إجمالي الموكلين', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ClientFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.person_add_rounded, size: 16),
                    label: const Text('إضافة موكل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                      itemCount: provider.clients.length > 2 ? 2 : provider.clients.length,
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
                            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.primaryGold),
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

              const SizedBox(height: 20),

              // Section Title: Sessions Today
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'جلسات اليوم',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SessionFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_rounded, color: AppTheme.primaryGold, size: 18),
                    label: const Text('إضافة جلسة', style: TextStyle(color: AppTheme.primaryGold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              todaySessions.isEmpty
                  ? WatermarkContainer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_busy_rounded, size: 48, color: AppTheme.textMuted),
                              const SizedBox(height: 8),
                              Text(
                                'لا توجد جلسات مسجلة اليوم. استمتع بيومك!',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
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
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondarySteel.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      session.courtName,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const StatusBadge(status: 'حرجة', type: 'hearing'),
                                ],
                              ),
                              const SizedBox(height: 8),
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
                                        MaterialPageRoute(
                                          builder: (_) => CaseDetailScreen(caseModel: caseObj),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.folder_open_rounded, size: 16, color: AppTheme.primaryGold),
                                    label: const Text('فتح القضية', style: TextStyle(color: AppTheme.primaryGold, fontSize: 13)),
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

              const SizedBox(height: 20),

              // Financial Overview Card with Edit button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الملخص المالي السريع', style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: AppTheme.primaryGold, size: 20),
                    tooltip: 'تعديل الملخص المالي',
                    onPressed: () => _showFinancialEditDialog(context, provider),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              WatermarkContainer(
                backgroundColor: AppTheme.mahoganySurface,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('المحصل الإجمالي:'),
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
                    const Divider(height: 20, color: Color(0x44C59B27)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('المتبقي للتحصيل:'),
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
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStatChip(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryGold, size: 20),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.onHero,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
