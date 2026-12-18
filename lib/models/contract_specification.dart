class ContractSpecification {
  static const String jsonSchemaAndSummary = r'''
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "LawyerAgendaFoundationalContract",
  "description": "العقد التأسيسي لأجندة المحامي - المخطط المرجعي والكيانات الستة",
  "type": "object",
  "properties": {
    "entities": {
      "type": "object",
      "properties": {
        "Client": {
          "type": "object",
          "description": "كيان الموكل/العميل",
          "properties": {
            "id": { "type": "string", "mandatory": true, "validation": "UUID v4, Primary Key" },
            "name": { "type": "string", "mandatory": true, "validation": "Non-empty string, max 150 chars" },
            "phone": { "type": "string", "mandatory": true, "validation": "Egyptian mobile format regex or valid digits" },
            "nationalId": { "type": "string", "mandatory": false, "validation": "14 digits if Egyptian national ID, or commercial register" },
            "address": { "type": "string", "mandatory": false, "validation": "Text string" },
            "notes": { "type": "string", "mandatory": false, "validation": "Optional text" }
          },
          "relations": { "hasMany": ["Case"] }
        },
        "Case": {
          "type": "object",
          "description": "كيان القضية / الدعوى القانونية",
          "properties": {
            "id": { "type": "string", "mandatory": true, "validation": "UUID v4, Primary Key" },
            "caseNumber": { "type": "string", "mandatory": true, "validation": "Format: رقم/سنة/نوع" },
            "courtName": { "type": "string", "mandatory": true, "validation": "Valid Egyptian court name" },
            "circleNumber": { "type": "string", "mandatory": false, "validation": "Text/Number of circle" },
            "clientId": { "type": "string", "mandatory": true, "validation": "Foreign Key referencing Client.id" },
            "opponentName": { "type": "string", "mandatory": false, "validation": "Text string" },
            "caseType": { "type": "string", "mandatory": true, "validation": "Enum: Civil, Criminal, Family, Commercial, Administrative, Labor" },
            "status": { "type": "string", "mandatory": true, "validation": "Enum: Active, Judged, Suspended, Archived" },
            "notes": { "type": "string", "mandatory": false, "validation": "Optional text" }
          },
          "relations": {
            "belongsTo": "Client",
            "hasMany": ["Hearing", "Deadline", "Task", "AuditEntry", "Financial"]
          }
        },
        "Hearing": {
          "type": "object",
          "description": "كيان الجلسة القضائية",
          "properties": {
            "id": { "type": "string", "mandatory": true, "validation": "UUID v4, Primary Key" },
            "caseId": { "type": "string", "mandatory": true, "validation": "Foreign Key referencing Case.id" },
            "sessionDate": { "type": "string", "mandatory": true, "validation": "ISO-8601 DateTime" },
            "requiredAction": { "type": "string", "mandatory": true, "validation": "Required court action/pleading" },
            "decision": { "type": "string", "mandatory": false, "validation": "Post-session court decision" },
            "priority": { "type": "string", "mandatory": true, "validation": "Enum: Normal, Urgent, Critical" },
            "isCompleted": { "type": "boolean", "mandatory": true, "validation": "Boolean flag" }
          },
          "relations": { "belongsTo": "Case" }
        },
        "Deadline": {
          "type": "object",
          "description": "كيان الموعد الإجرائي والطعون",
          "properties": {
            "id": { "type": "string", "mandatory": true, "validation": "UUID v4, Primary Key" },
            "caseId": { "type": "string", "mandatory": true, "validation": "Foreign Key referencing Case.id" },
            "title": { "type": "string", "mandatory": true, "validation": "Non-empty string" },
            "dueDate": { "type": "string", "mandatory": true, "validation": "ISO-8601 DateTime" },
            "status": { "type": "string", "mandatory": true, "validation": "Enum: Pending, Completed, Expired" }
          },
          "relations": { "belongsTo": "Case" }
        },
        "Task": {
          "type": "object",
          "description": "كيان المهام الداخلية للمكتب",
          "properties": {
            "id": { "type": "string", "mandatory": true, "validation": "UUID v4, Primary Key" },
            "caseId": { "type": "string", "mandatory": false, "validation": "Optional Foreign Key referencing Case.id" },
            "title": { "type": "string", "mandatory": true, "validation": "Non-empty string" },
            "assignedTo": { "type": "string", "mandatory": true, "validation": "Lawyer/Assistant name" },
            "dueDate": { "type": "string", "mandatory": true, "validation": "ISO-8601 DateTime" },
            "isCompleted": { "type": "boolean", "mandatory": true, "validation": "Boolean flag" }
          },
          "relations": { "belongsTo": "Case (Optional)" }
        },
        "AuditEntry": {
          "type": "object",
          "description": "كيان سجل التدقيق والتتبع القانوني",
          "properties": {
            "id": { "type": "string", "mandatory": true, "validation": "UUID v4, Primary Key" },
            "entityName": { "type": "string", "mandatory": true, "validation": "Name of modified entity" },
            "entityId": { "type": "string", "mandatory": true, "validation": "ID of modified entity" },
            "action": { "type": "string", "mandatory": true, "validation": "Enum: Create, Update, Delete" },
            "timestamp": { "type": "string", "mandatory": true, "validation": "ISO-8601 DateTime" },
            "user": { "type": "string", "mandatory": true, "validation": "Username/Lawyer performing action" }
          },
          "relations": {}
        }
      }
    },
    "systemEnums": {
      "caseStatus": ["متداولة", "محكومة", "معلقة", "أرشيفية"],
      "hearingPriority": ["عادية", "عاجلة", "حرجة"],
      "deadlineStatus": ["قيد الانتظار", "مكتمل", "منتهي الصلاحية"],
      "taskStatus": ["قيد التنفيذ", "مكتمل"],
      "auditAction": ["إضافة", "تعديل", "حذف"]
    },
    "assumptions": [
      "نظام الإشعارات والتقويم يعتمد على تواريخ الجلسات والمواعيد الإجرائية بالتوقيت المحلي لجمهورية مصر العربية.",
      "سجل التدقيق (AuditEntry) يعمل تلقائياً عند أي عملية تعديل أو حذف في قواعد البيانات لضمان الموثوقية القانونية.",
      "العلاقات بين الجداول تعتمد على مفتاح أساسي من نوع UUID ومفاتيح أجنبية مطابقة."
    ]
  }
}
''';

  static String getSummaryText() {
    return 'ملخص العقد التأسيسي لأجندة المحامي: تم تعريف الكيانات الستة الرئيسية (Client, Case, Hearing, Deadline, Task, AuditEntry) بكامل خصائصها وأنواعها وعلاقاتها والمفاتيح الأجنبية، مع تحديد الحالات المسموحة (Enums) وصياغة Schema موحدة بالكامل مع فرض قيود التحقق والافتراضات التنظيمية.';
  }
}
