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
  final _actionController = TextEditingController();
  final _decisionController = TextEditingController();
  String _priority = 'عادية'; // Mapping to hearingPriority enum

  @override
  void dispose() {
    _actionController.dispose();
    _decisionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final cases = provider.cases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('نموذج الإدخال السريع للجلسة/المهمة'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      child: Text('${c.caseNumber} (${c.clientName})'),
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
                  value: _priority,
                  dropdownColor: AppTheme.mahoganyCard,
                  decoration: const InputDecoration(
                    labelText: 'درجة الأولوية (حسب العقد التأسيسي)',
                    border: OutlineInputBorder(),
                  ),
                  items: ['عادية', 'عاجلة', 'حرجة'].map((p) {
                    return DropdownMenuItem(value: p, child: Text(p));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _priority = val);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تاريخ الجلسة: ${_sessionDate.year}-${_sessionDate.month}-${_sessionDate.day}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _sessionDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setState(() {
                            _sessionDate = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.date_range_rounded),
                      label: const Text('تغيير التاريخ'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _actionController,
                  decoration: const InputDecoration(
                    labelText: 'الطلبات والمهام المطلوبة (إعلان، تقديم مستندات...)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (val) => val == null || val.isEmpty ? 'الرجاء إدخال الطلبات' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _decisionController,
                  decoration: const InputDecoration(
                    labelText: 'القرار (إن وجد)',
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
                        final newSession = SessionModel(
                          id: const Uuid().v4(),
                          caseId: caseObj.id,
                          caseNumber: caseObj.caseNumber,
                          clientName: caseObj.clientName,
                          courtName: caseObj.courtName,
                          sessionDate: _sessionDate,
                          requiredAction: '${_actionController.text} [أولوية: $_priority]',
                          decision: _decisionController.text,
                          isCompleted: false,
                        );

                        provider.addSession(newSession);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تمت إضافة الجلسة بنجاح')),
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
