import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/client_model.dart';
import '../models/case_model.dart';
import '../models/session_model.dart';
import '../models/financial_model.dart';
import '../ai/ai_settings.dart';

class AppProvider with ChangeNotifier {
  List<ClientModel> _clients = [];
  List<CaseModel> _cases = [];
  List<SessionModel> _sessions = [];
  List<FinancialModel> _financials = [];

  bool _isLoading = false;
  String _lawyerName = 'الأستاذ / المحامي';
  String _officeName = 'مكتب المحاماة والاستشارات القانونية';

  AiSettings _aiSettings = AiSettings(
    apiKey: '',
    modelName: 'gemini-flash-latest',
    redactData: true,
  );

  List<ClientModel> get clients => _clients;
  List<CaseModel> get cases => _cases;
  List<SessionModel> get sessions => _sessions;
  List<FinancialModel> get financials => _financials;
  bool get isLoading => _isLoading;
  String get lawyerName => _lawyerName;
  String get officeName => _officeName;
  AiSettings get aiSettings => _aiSettings;

  AppProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    
    _lawyerName = prefs.getString('lawyer_name') ?? 'الأستاذ / أحمد المحامي';
    _officeName = prefs.getString('office_name') ?? 'مكتب النقض والاستشارات القانونية';

    final aiJson = prefs.getString('ai_settings_data');
    if (aiJson != null) {
      try {
        _aiSettings = AiSettings.fromJson(jsonDecode(aiJson) as Map<String, dynamic>);
      } catch (_) {}
    }

    final clientsString = prefs.getString('clients_data');
    if (clientsString != null) {
      final List<dynamic> decoded = jsonDecode(clientsString) as List<dynamic>;
      _clients = decoded.map((e) => ClientModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      _clients = [
        ClientModel(
          id: 'c1',
          name: 'شركة النيل للصناعات الغذائية',
          phone: '01012345678',
          nationalId: '38510120102345',
          address: 'وسط البلد، القاهرة',
          notes: 'مواعيد العمل صباحاً',
        ),
        ClientModel(
          id: 'c2',
          name: 'محمود عبد التواب حسن',
          phone: '01234567890',
          nationalId: '29005120105678',
          address: 'الجيزة، الهرم',
          notes: 'موكل في قضايا مدنية',
        ),
      ];
    }

    final casesString = prefs.getString('cases_data');
    if (casesString != null) {
      final List<dynamic> decoded = jsonDecode(casesString) as List<dynamic>;
      _cases = decoded.map((e) => CaseModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      _cases = [
        CaseModel(
          id: 'case1',
          caseNumber: '1425 لسنة 2024 مدني كلي',
          courtName: 'محكمة جنوب القاهرة الابتدائية',
          circleNumber: 'دائرة 12 مدني',
          clientId: 'c1',
          clientName: 'شركة النيل للصناعات الغذائية',
          opponentName: 'شركة الأفق للتجارة',
          caseType: 'مدني',
          status: 'متداولة',
          notes: 'مطالبة مالية بقيمة 500 ألف جنيه',
        ),
        CaseModel(
          id: 'case2',
          caseNumber: '890 لسنة 2024 عمالي',
          courtName: 'محكمة شمال الجيزة',
          circleNumber: 'دائرة 5 عمال',
          clientId: 'c2',
          clientName: 'محمود عبد التواب حسن',
          opponentName: 'مصنع السلاب للأثاث',
          caseType: 'عمالي',
          status: 'متداولة',
          notes: 'تعويض عن فصل تعسفي',
        ),
      ];
    }

    final sessionsString = prefs.getString('sessions_data');
    if (sessionsString != null) {
      final List<dynamic> decoded = jsonDecode(sessionsString) as List<dynamic>;
      _sessions = decoded.map((e) => SessionModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      final now = DateTime.now();
      _sessions = [
        SessionModel(
          id: 's1',
          caseId: 'case1',
          caseNumber: '1425 لسنة 2024 مدني كلي',
          clientName: 'شركة النيل للصناعات الغذائية',
          courtName: 'محكمة جنوب القاهرة الابتدائية',
          sessionDate: now.add(const Duration(days: 1)),
          requiredAction: 'تقديم المستندات والرد على الخصم',
          decision: 'تأجيل للاطلاع وإعلان الخصم',
          isCompleted: false,
        ),
        SessionModel(
          id: 's2',
          caseId: 'case2',
          caseNumber: '890 لسنة 2024 عمالي',
          clientName: 'محمود عبد التواب حسن',
          courtName: 'محكمة شمال الجيزة',
          sessionDate: now,
          requiredAction: 'مرافعة شفوية وتقديم المذكرات',
          decision: 'حجز الدعوى للحكم',
          isCompleted: false,
        ),
      ];
    }

    final financialsString = prefs.getString('financials_data');
    if (financialsString != null) {
      final List<dynamic> decoded = jsonDecode(financialsString) as List<dynamic>;
      _financials = decoded.map((e) => FinancialModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      _financials = [
        FinancialModel(
          id: 'f1',
          caseId: 'case1',
          caseNumber: '1425 لسنة 2024 مدني كلي',
          clientName: 'شركة النيل للصناعات الغذائية',
          totalAmount: 25000,
          paidAmount: 10000,
          date: DateTime.now().subtract(const Duration(days: 5)),
          description: 'دفعة مقدم أتعاب المحاماة',
        ),
        FinancialModel(
          id: 'f2',
          caseId: 'case2',
          caseNumber: '890 لسنة 2024 عمالي',
          clientName: 'محمود عبد التواب حسن',
          totalAmount: 8000,
          paidAmount: 8000,
          date: DateTime.now().subtract(const Duration(days: 10)),
          description: 'سداد كامل الأتعاب',
        ),
      ];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lawyer_name', _lawyerName);
    await prefs.setString('office_name', _officeName);
    await prefs.setString('ai_settings_data', jsonEncode(_aiSettings.toJson()));
    await prefs.setString('clients_data', jsonEncode(_clients.map((e) => e.toJson()).toList()));
    await prefs.setString('cases_data', jsonEncode(_cases.map((e) => e.toJson()).toList()));
    await prefs.setString('sessions_data', jsonEncode(_sessions.map((e) => e.toJson()).toList()));
    await prefs.setString('financials_data', jsonEncode(_financials.map((e) => e.toJson()).toList()));
  }

  Future<void> updateProfile(String lawyer, String office) async {
    _lawyerName = lawyer;
    _officeName = office;
    await saveData();
    notifyListeners();
  }

  Future<void> updateAiSettings(AiSettings settings) async {
    _aiSettings = settings;
    await saveData();
    notifyListeners();
  }

  Future<void> deleteAiApiKey() async {
    _aiSettings = AiSettings(
      apiKey: '',
      modelName: _aiSettings.modelName,
      redactData: _aiSettings.redactData,
    );
    await saveData();
    notifyListeners();
  }

  // Client Operations
  Future<void> addClient(ClientModel client) async {
    _clients.add(client);
    await saveData();
    notifyListeners();
  }

  Future<void> updateClient(ClientModel client) async {
    final index = _clients.indexWhere((element) => element.id == client.id);
    if (index != -1) {
      _clients[index] = client;
      await saveData();
      notifyListeners();
    }
  }

  Future<void> deleteClient(String id) async {
    _clients.removeWhere((element) => element.id == id);
    await saveData();
    notifyListeners();
  }

  // Case Operations
  Future<void> addCase(CaseModel caseModel) async {
    _cases.add(caseModel);
    await saveData();
    notifyListeners();
  }

  Future<void> updateCase(CaseModel caseModel) async {
    final index = _cases.indexWhere((element) => element.id == caseModel.id);
    if (index != -1) {
      _cases[index] = caseModel;
      await saveData();
      notifyListeners();
    }
  }

  Future<void> deleteCase(String id) async {
    _cases.removeWhere((element) => element.id == id);
    _sessions.removeWhere((element) => element.caseId == id);
    _financials.removeWhere((element) => element.caseId == id);
    await saveData();
    notifyListeners();
  }

  // Session Operations
  Future<void> addSession(SessionModel session) async {
    _sessions.add(session);
    await saveData();
    notifyListeners();
  }

  Future<void> updateSession(SessionModel session) async {
    final index = _sessions.indexWhere((element) => element.id == session.id);
    if (index != -1) {
      _sessions[index] = session;
      await saveData();
      notifyListeners();
    }
  }

  Future<void> deleteSession(String id) async {
    _sessions.removeWhere((element) => element.id == id);
    await saveData();
    notifyListeners();
  }

  // Financial Operations
  Future<void> addFinancial(FinancialModel financial) async {
    _financials.add(financial);
    await saveData();
    notifyListeners();
  }

  Future<void> updateFinancial(FinancialModel financial) async {
    final index = _financials.indexWhere((element) => element.id == financial.id);
    if (index != -1) {
      _financials[index] = financial;
      await saveData();
      notifyListeners();
    }
  }

  Future<void> deleteFinancial(String id) async {
    _financials.removeWhere((element) => element.id == id);
    await saveData();
    notifyListeners();
  }
}
