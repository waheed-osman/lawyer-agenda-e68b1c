import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../core/app_theme.dart';
import '../models/financial_model.dart';
import '../providers/app_provider.dart';

class FinancialFormScreen extends StatefulWidget {
  const FinancialFormScreen({super.key});

  @override
  State<FinancialFormScreen> createState() => _FinancialFormScreenState();
}

class _FinancialFormScreenState extends State<FinancialFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCaseId;
  final _totalController = TextEditingController();
  final _paidController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _totalController.dispose();
    _paidController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final cases = provider.cases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل معاملة مالية وأتعاب'),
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
                    labelText: 'القضية ورقم الدعوى',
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
                TextFormField(
                  controller: _totalController,
                  decoration: const InputDecoration(
                    labelText: 'إجمالي الأتعاب المتفق عليها (ج.م)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) => val == null || double.tryParse(val) == null ? 'قيمة غير صحيحة' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _paidController,
                  decoration: const InputDecoration(
                    labelText: 'المبلغ المدفوع حالياً (ج.م)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) => val == null || double.tryParse(val) == null ? 'قيمة غير صحيحة' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'بيان الدفعة (مقدم أتعاب، رسم دعوى...)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'حقل مطلوب' : null,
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
                        final financial = FinancialModel(
                          id: const Uuid().v4(),
                          caseId: caseObj.id,
                          caseNumber: caseObj.caseNumber,
                          clientName: caseObj.clientName,
                          totalAmount: double.parse(_totalController.text),
                          paidAmount: double.parse(_paidController.text),
                          date: DateTime.now(),
                          description: _descController.text,
                        );

                        provider.addFinancial(financial);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم حفظ المعاملة المالية بنجاح')),
                        );
                      }
                    },
                    child: const Text('حفظ المعاملة المالية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
