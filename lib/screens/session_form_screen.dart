import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../core/app_theme.dart';
import '../models/session_model.dart';
import '../providers/app_provider.dart';

class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key});

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCaseId;
  DateTime _sessionDate = DateTime.now().add(const Duration(days: 1));
  String _requiredAction = 'مرافعة';
  final _decisionController = TextEditingController();

  @override
  void dispose() {
    _decisionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final cases = provider.cases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إجدال / إضافة جلسة جديدة'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedCaseId,
                  dropdownColor: AppTheme.mahoganyCard,
                  decoration: const InputDecoration(
                    labelText: 'اختر القضية ورقم الدعوى',
                    border: OutlineInputBorder(),
                  ),
                  items: cases.map((c) {
                    return DropdownMenuItem(
                      value: c.id,
                      child: Text('${c.caseNumber} - ${c.clientName}'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCaseId = val;
                    });
                  },
                  validator: (val) => val == null ? 'الرجاء اختيار القضية' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _requiredAction,
                  dropdownColor: AppTheme.mahoganyCard,
                  decoration: const InputDecoration(
                    labelText: 'نوع الجلسة / الطلب القضائي',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    'مرافعة',
                    'حكم',
                    'تأجيل لإعلان',
                    'خبراء',
                    'تحقيق',
                    'موعد',
                    'تقديم على شهادة',
                    'معارضة',
                    'استئناف',
                    'نقض',
                  ].map((act) {
                    return DropdownMenuItem(value: act, child: Text(act));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _requiredAction = val);
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('تاريخ الجلسة القادمة'),
                  subtitle: Text('${_sessionDate.year}-${_sessionDate.month}-${_sessionDate.day}', style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.calendar_today_rounded, color: AppTheme.primaryGold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0x44C59B27)),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _sessionDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() {
                        _sessionDate = picked;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _decisionController,
                  decoration: const InputDecoration(
                    labelText: 'القرار السابق أو المطلوب تسجيله',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.mahoganyDark,
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate() && _selectedCaseId != null) {
                        final caseObj = cases.firstWhere((c) => c.id == _selectedCaseId);
                        final session = SessionModel(
                          id: const Uuid().v4(),
                          caseId: caseObj.id,
                          caseNumber: caseObj.caseNumber,
                          clientName: caseObj.clientName,
                          courtName: caseObj.courtName,
                          sessionDate: _sessionDate,
                          requiredAction: _requiredAction,
                          decision: _decisionController.text,
                          isCompleted: false,
                        );

                        provider.addSession(session);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم إدراج الجلسة في الأجندة بنجاح')),
                        );
                      }
                    },
                    child: const Text('حفظ الجلسة في الأجندة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
