class FinancialModel {
  final String id;
  final String caseId;
  final String caseNumber;
  final String clientName;
  final double totalAmount; // إجمالي الأتعاب والمصروفات
  final double paidAmount; // المبلغ المدفوع
  final DateTime date;
  final String description; // بيان الدفعة أو المصروف

  FinancialModel({
    required this.id,
    required this.caseId,
    required this.caseNumber,
    required this.clientName,
    required this.totalAmount,
    required this.paidAmount,
    required this.date,
    required this.description,
  });

  double get remainingAmount => totalAmount - paidAmount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'caseId': caseId,
        'caseNumber': caseNumber,
        'clientName': clientName,
        'totalAmount': totalAmount,
        'paidAmount': paidAmount,
        'date': date.toIso8601String(),
        'description': description,
      };

  factory FinancialModel.fromJson(Map<String, dynamic> json) => FinancialModel(
        id: json['id'] as String,
        caseId: json['caseId'] as String? ?? '',
        caseNumber: json['caseNumber'] as String? ?? '',
        clientName: json['clientName'] as String? ?? '',
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
        date: DateTime.parse(json['date'] as String),
        description: json['description'] as String? ?? '',
      );
}
