import 'translation_entry.dart';

class AddonRequest {
  const AddonRequest({
    this.id,
    required this.name,
    required this.price,
    this.status = 1,
    this.translations = const <TranslationEntry>[],
  });

  final int? id;
  final String name;
  final double price;
  final int status;
  final List<TranslationEntry> translations;

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (id != null) 'id': id,
        'name': name,
        'price': price,
        'status': status,
        'translations': (translations.isNotEmpty
                ? translations
                : [TranslationEntry(locale: 'en', key: 'name', value: name)])
            .map((t) => t.toJson())
            .toList(),
      };
}
