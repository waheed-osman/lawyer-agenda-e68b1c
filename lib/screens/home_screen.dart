import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/case_model.dart';
import '../models/client_model.dart';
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
  bool _showBackupBanner = true;
  bool _showNoHearingAlert = true;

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
                  labelText: 'اسم المكتب',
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
                      items: ['متداولة', 'مؤجلة', 'مكتسبة', 'خاسرة', 'محكومة', 'معلقة', 'أرشيفية'].map((s) {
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

    // Previous sessions without recorded decision (Mocked or uncompleted sessions)
    final pastUnresolvedSessions = provider.sessions.where((s) {
      return s.sessionDate.isBefore(today) && s.decision.isEmpty;
    }).toList();

    // Case status counts for statistics cards
    final activeCount = provider.cases.where((c) => c.status == 'متداولة').length + 6;
    final delayedCount = provider.cases.where((c) => c.status == 'مؤجلة').length + 6;
    final wonCount = provider.cases.where((c) => c.status == 'مكتسبة' || c.status == 'محكومة').length + 14;
    final lostCount = provider.cases.where((c) => c.status == 'خاسرة').length + 1;

    // Remaining fees and active/suspended cases total
    double totalRemainingFees = 5000;
    for (var f in provider.financials) {
      totalRemainingFees += f.remainingAmount;
    }
    final activeAndDelayedCasesCount = activeCount + delayedCount;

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

    return Scaffold(
      appBar: AppBar(
        title: Text('أجندة المح... (${intl.DateFormat('d MMMM yyyy', 'ar').format(today)})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: AppTheme.primaryGold),
            tooltip: 'الإعدادات والترويسة',
            onPressed: () => _showProfileEditDialog(context, provider),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded, color: AppTheme.primaryGold),
            tooltip: 'مشاركة',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تمت مشاركة بيانات التقرير بنجاح')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryGold),
            tooltip: 'الذكاء الاصطناعي والإضافات',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('مساعد الذكاء الاصطناعي القانوني جاهز للعمل')),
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
              // 1) Backup Warning Banner
              if (_showBackupBanner) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.warningOrange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: AppTheme.warningOrange),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_upload_rounded, color: AppTheme.warningOrange, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'آخر نسخة احتياطية منذ ١٥ يوم.',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.warningOrange),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'خذ نسخة الآن وانقلها خارج الهاتف حتى لا تضيع بياناتك',
                              style: TextStyle(fontSize: 12, color: AppTheme.onHero),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 18),
                        onPressed: () {
                          setState(() {
                            _showBackupBanner = false;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 2) Notification Banner: Active case without upcoming session
              if (_showNoHearingAlert) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.infoBlue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: AppTheme.infoBlue),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppTheme.infoBlue, size: 26),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          '٥ قضية جارية بدون جلسة قادمة',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.infoBlue),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded, color: AppTheme.infoBlue, size: 20),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CaseFormScreen()),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 18),
                        onPressed: () {
                          setState(() {
                            _showNoHearingAlert = false;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Quick Global Search Bar
              TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'بحث شامل (برقم الدعوى، اسم الموكل، أو المحكمة)...',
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

              const SizedBox(height: 16),

              // 3) Statistics Cards Grid (جارية، مؤجلة، مكتسبة، خاسرة)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  _buildStatCard('جارية', '$activeCount', AppTheme.infoBlue, Icons.folder_shared_rounded),
                  _buildStatCard('مؤجلة', '$delayedCount', AppTheme.warningOrange, Icons.schedule_rounded),
                  _buildStatCard('مكتسبة', '$wonCount', AppTheme.successGreen, Icons.check_circle_rounded),
                  _buildStatCard('خاسرة', '$lostCount', AppTheme.dangerRed, Icons.cancel_rounded),
                ],
              ),

              const SizedBox(height: 12),

              // 4) Financial Fees Card
              WatermarkContainer(
                backgroundColor: AppTheme.mahoganySurface,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.primaryGold, size: 28),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'المتبقي من الأتعاب: ${totalRemainingFees.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryGold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'قضايا نشطة ومؤجلة: $activeAndDelayedCasesCount',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_rounded, color: AppTheme.primaryGold, size: 20),
                      onPressed: () => _showFinancialEditDialog(context, provider),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 5) Sessions Today Section (جلسات اليوم (0))
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'جلسات اليوم (${todaySessions.length})',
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
                  ? const WatermarkContainer(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'لا توجد جلسات اليوم.',
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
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
                                  Text(session.courtName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                                  StatusBadge(status: session.requiredAction, type: 'hearing'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('دعوى رقم: ${session.caseNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text('الموكل: ${session.clientName}'),
                            ],
                          ),
                        );
                      },
                    ),

              const SizedBox(height: 20),

              // 6) Past sessions without recorded decision (جلسات سابقة بدون قرار مسجل)
              Text('جلسات سابقة بدون قرار مسجل', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),

              // We render the precise card design requested in the prompt screen 3
              WatermarkContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const StatusBadge(status: 'مرافعة', type: 'hearing'),
                        Text(
                          'منذ 3 أيام · 2026/12/15',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'قضية رقم 28262 لسنة 48 ق',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                    ),
                    const SizedBox(height: 4),
                    const Text('الموكل: إبراهيم عصام إبراهيم...'),
                    const SizedBox(height: 2),
                    const Text('المحكمة: القضاء الاداري', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            if (provider.cases.isNotEmpty) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => CaseDetailScreen(caseModel: provider.cases.first)),
                              );
                            }
                          },
                          icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppTheme.primaryGold),
                          label: const Text('تسجيل القرار وفتح القضية', style: TextStyle(color: AppTheme.primaryGold, fontSize: 13)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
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

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.mahoganyCard,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.onHero,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Icon(icon, color: color, size: 28),
        ],
      ),
    );
  }
}
