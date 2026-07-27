class Translation {
  final int id;
  final String name;
  final String abbreviate;
  final String language;
  final String description;
  final bool isDefault;

  const Translation({
    required this.id,
    required this.name,
    required this.abbreviate,
    required this.language,
    this.description = '',
    this.isDefault = false,
  });

  factory Translation.fromJson(Map<String, dynamic> json) {
    return Translation(
      id: json['id'] as int,
      name: json['name'] as String,
      abbreviate: json['abbreviate'] as String,
      language: json['language'] as String,
      description: json['description'] as String? ?? '',
      isDefault: (json['is_default'] as num?)?.toInt() == 1 ||
          json['is_default'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'abbreviate': abbreviate,
      'language': language,
      'description': description,
      'is_default': isDefault ? 1 : 0,
    };
  }

  static const russianSynodal = Translation(
    id: 1,
    name: 'Синодальный перевод',
    abbreviate: 'СП',
    language: 'ru',
    description:
        'Перевод Библии на русский язык, выполненный в 1876 году',
    isDefault: true,
  );

  static const modernRussian = Translation(
    id: 2,
    name: 'Современный русский перевод',
    abbreviate: 'СРП',
    language: 'ru',
    description: 'Современный русский перевод Российского Библейского общества',
  );

  static const kingJames = Translation(
    id: 3,
    name: 'King James Version',
    abbreviate: 'KJV',
    language: 'en',
    description: 'King James Version (1611/1769), public domain',
  );

  static const defaultTranslations = [
    russianSynodal,
    modernRussian,
    kingJames,
  ];

  static Translation? byId(int id) {
    for (final t in defaultTranslations) {
      if (t.id == id) return t;
    }
    return null;
  }

  static String abbreviateFor(int id) => byId(id)?.abbreviate ?? 'T$id';
}
