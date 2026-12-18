class SessionModel {
  final String id;
  final String caseId;
  final String caseNumber;
  final String clientName;
  final String courtName;
  final DateTime sessionDate;
  final String requiredAction; // طلبات الجلسة (إعلان، تقديم مستندات، مرافعة، حكم)
  final String decision; // القرار السابق أو الحالي
  final bool isCompleted;

  SessionModel({
    required this.id,
    required this.caseId,
    required this.caseNumber,
    required this.clientName,
    required this.courtName,
    required this.sessionDate,
    required this.requiredAction,
    required this.decision,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'caseId': caseId,
        'caseNumber': caseNumber,
        'clientName': clientName,
        'courtName': courtName,
        'sessionDate': sessionDate.toIso8601String(),
        'requiredAction': requiredAction,
        'decision': decision,
        'isCompleted': isCompleted,
      };

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
        id: json['id'] as String,
        caseId: json['caseId'] as String,
        caseNumber: json['caseNumber'] as String,
        clientName: json['clientName'] as String,
        courtName: json['courtName'] as String,
        sessionDate: DateTime.parse(json['sessionDate'] as String),
        requiredAction: json['requiredAction'] as String? ?? '',
        decision: json['decision'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
