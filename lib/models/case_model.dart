class CaseModel {
  final String id;
  final String caseNumber; // رقم الدعوى
  final String courtName; // المحكمة (مثل محكمة استئناف عالي القاهرة)
  final String circleNumber; // رقم الدائرة
  final String clientId; // معرف الموكل
  final String clientName; // اسم الموكل (للسهولة)
  final String opponentName; // اسم الخصم
  final String caseType; // نوع القضية (مدني، جنائي، أسرة، تجاري، إداري)
  final String status; // متداولة، محكومة، معلقة، مؤرشفة
  final String notes;

  CaseModel({
    required this.id,
    required this.caseNumber,
    required this.courtName,
    required this.circleNumber,
    required this.clientId,
    required this.clientName,
    required this.opponentName,
    required this.caseType,
    required this.status,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'caseNumber': caseNumber,
        'courtName': courtName,
        'circleNumber': circleNumber,
        'clientId': clientId,
        'clientName': clientName,
        'opponentName': opponentName,
        'caseType': caseType,
        'status': status,
        'notes': notes,
      };

  factory CaseModel.fromJson(Map<String, dynamic> json) => CaseModel(
        id: json['id'] as String,
        caseNumber: json['caseNumber'] as String,
        courtName: json['courtName'] as String,
        circleNumber: json['circleNumber'] as String? ?? '',
        clientId: json['clientId'] as String,
        clientName: json['clientName'] as String? ?? '',
        opponentName: json['opponentName'] as String? ?? '',
        caseType: json['caseType'] as String? ?? 'مدني',
        status: json['status'] as String? ?? 'متداولة',
        notes: json['notes'] as String? ?? '',
      );
}
