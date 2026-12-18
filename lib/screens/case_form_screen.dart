import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../core/app_theme.dart';
import '../models/case_model.dart';
import '../providers/app_provider.dart';

class CaseFormScreen extends StatefulWidget {
  const CaseFormScreen({super.key});

  @override
  State<CaseFormScreen> createState() => _CaseFormScreenState();
}

class _CaseFormScreenState extends State<CaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _caseNumberController = TextEditingController();
  final _courtNameController = TextEditingController();
  final _circleNumberController = TextEditingController();
  final _opponentController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedClientId;
  String _caseType = 'مدني';
  String _status = 'متداولة';

  @override
  void dispose() {
    _caseNumberController.dispose();
    _courtNameController.dispose();
    _circleNumberController.dispose();
    _opponentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final clients = provider.clients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل قضية جديدة'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedClientId,
                  dropdownColor: AppTheme.mahoganyCard,
                  decoration: const InputDecoration(
                    labelText: 'الموكل صاحب القضية',
                    border: OutlineInputBorder(),
                  ),
                  items: clients.map((c) {
                    return DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedClientId = val;
                    });
                  },
                  validator: (val) => val == null ? 'الرجاء اختيار الموكل' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _caseNumberController,
                  decoration: const InputDecoration(
                    labelText: 'رقم الدعوى والسنة (مثال: 1425 لسنة 2024)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'حقل مطلوب' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _courtNameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم المحكمة (مثال: محكمة جنوب القاهرة)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'حقل مطلوب' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _circleNumberController,
                  decoration: const InputDecoration(
                    labelText: 'رقم الدائرة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _opponentController,
                  decoration: const InputDecoration(
                    labelText: 'اسم الخصم',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _caseType,
                  dropdownColor: AppTheme.mahoganyCard,
                  decoration: const InputDecoration(
                    labelText: 'نوع القضية',
                    border: OutlineInputBorder(),
                  ),
                  items: ['مدني', 'جنائي', 'أسرة', 'تجاري', 'إداري', 'عمالي'].map((t) {
                    return DropdownMenuItem(value: t, child: Text(t));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _caseType = val);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظات قانونية وملخص الدعوى',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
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
                      if (_formKey.currentState!.validate() && _selectedClientId != null) {
                        final client = clients.firstWhere((c) => c.id == _selectedClientId);
                        final newCase = CaseModel(
                          id: const Uuid().v4(),
                          caseNumber: _caseNumberController.text,
                          courtName: _courtNameController.text,
                          circleNumber: _circleNumberController.text,
                          clientId: client.id,
                          clientName: client.name,
                          opponentName: _opponentController.text,
                          caseType: _caseType,
                          status: _status,
                          notes: _notesController.text,
                        );

                        provider.addCase(newCase);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تسجيل القضية بنجاح')),
                        );
                      }
                    },
                    child: const Text('حفظ القضية في سجل المكتب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
