class AiSettings {
  final String apiKey;
  final String modelName;
  final bool redactData;

  AiSettings({
    required this.apiKey,
    required this.modelName,
    required this.redactData,
  });

  Map<String, dynamic> toJson() => {
        'apiKey': apiKey,
        'modelName': modelName,
        'redactData': redactData,
      };

  factory AiSettings.fromJson(Map<String, dynamic> json) => AiSettings(
        apiKey: json['apiKey'] as String? ?? '',
        modelName: json['modelName'] as String? ?? 'gemini-flash-latest',
        redactData: json['redactData'] as bool? ?? true,
      );
}
