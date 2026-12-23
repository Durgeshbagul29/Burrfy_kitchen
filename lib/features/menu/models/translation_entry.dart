class TranslationEntry {
  const TranslationEntry({
    required this.locale,
    required this.key,
    required this.value,
  });

  final String locale;
  final String key;
  final String value;

  factory TranslationEntry.fromJson(Map<String, dynamic> json) =>
      TranslationEntry(
        locale: (json['locale'] ?? 'en').toString(),
        key: (json['key'] ?? '').toString(),
        value: (json['value'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'locale': locale,
        'key': key,
        'value': value,
      };
}
