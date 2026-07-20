import 'llibre_cataleg.dart';

class ResultatLlibrePublic {
  const ResultatLlibrePublic({
    required this.millorEdicio,
    required this.edicions,
    required this.coincidenciaPrincipal,
    required this.fonts,
  });

  final LlibreCataleg millorEdicio;
  final List<LlibreCataleg> edicions;
  final bool coincidenciaPrincipal;
  final List<String> fonts;

  int get totalEdicions => edicions.length;

  static String etiquetaIdioma(String codi) {
    switch (codi.trim().toLowerCase()) {
      case 'val':
        return 'Valencià';
      case 'ca':
      case 'cat':
        return 'Català';
      case 'es':
      case 'spa':
        return 'Castellà';
      case 'fr':
      case 'fra':
      case 'fre':
        return 'Francés';
      case 'en':
      case 'eng':
        return 'Anglés';
      default:
        return codi.trim().isEmpty ? '' : codi.trim().toUpperCase();
    }
  }

  factory ResultatLlibrePublic.fromJson(Map<String, dynamic> json) {
    final rawEdicions = json['editions'];
    final edicions = rawEdicions is List
        ? rawEdicions
              .whereType<Map>()
              .map(
                (item) => _edicio(
                  Map<String, dynamic>.from(item),
                  fallbackId: json['source_id']?.toString() ?? '',
                ),
              )
              .toList()
        : <LlibreCataleg>[];
    final millor = _edicio(
      json,
      fallbackId: json['source_id']?.toString() ?? '',
    );

    return ResultatLlibrePublic(
      millorEdicio: millor,
      edicions: edicions.isEmpty ? [millor] : edicions,
      coincidenciaPrincipal: json['match_type'] != 'related',
      fonts: _llista(json['sources'] ?? json['source']),
    );
  }

  static LlibreCataleg _edicio(
    Map<String, dynamic> json, {
    required String fallbackId,
  }) {
    final isbn = _isbn(json['isbn13'] ?? json['isbn']);
    final source = _preferit(json['source']);
    final sourceId = json['source_id']?.toString() ?? fallbackId;

    return LlibreCataleg(
      id: 'ext_${sourceId.isNotEmpty ? sourceId : isbn}',
      titol: _preferit(json['title']),
      autor: _autor(json['authors'] ?? json['author']),
      pagines: _enter(json['pages']),
      editorial: _editorial(json['publisher'] ?? json['publishers']),
      isbn: isbn,
      anyPublicacio: _preferit(json['year'] ?? json['publish_date']),
      idioma: _normalitzarIdioma(json['language'] ?? json['languages']),
      etiquetes: _llista(json['subjects']).take(8).toList(),
      sinopsi: _preferit(json['description']),
      portadaUrl: _preferit(json['cover_url']),
      creatPer: source.isEmpty ? 'font pública' : source,
      dataCreacio: DateTime.now().toIso8601String(),
      dataActualitzacio: DateTime.now().toIso8601String(),
    );
  }

  static List<String> _llista(dynamic value) {
    final values = value is List ? value : [value];
    final result = <String>[];
    final seen = <String>{};
    for (final raw in values) {
      final text = raw?.toString().trim() ?? '';
      final key = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      if (text.isNotEmpty && seen.add(key)) result.add(text);
    }
    return result;
  }

  static String _preferit(dynamic value) {
    final values = _llista(value);
    return values.isEmpty
        ? ''
        : values.first.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _normalitzarIdioma(dynamic value) {
    final language = _preferit(value).toLowerCase();
    const aliases = {
      'cat': 'ca',
      'val': 'val',
      'spa': 'es',
      'fra': 'fr',
      'fre': 'fr',
      'eng': 'en',
    };
    return aliases[language] ?? language;
  }

  static String _isbn(dynamic value) {
    final values = _llista(value)
        .map((item) => item.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase())
        .where((item) => item.isNotEmpty)
        .toList();
    final isbn13 = values.where((item) => item.length == 13);
    return isbn13.isNotEmpty
        ? isbn13.first
        : (values.isEmpty ? '' : values.first);
  }

  static String _editorial(dynamic value) {
    final first = _preferit(value);
    final compact = first.length > 120 ? first.split(',').first.trim() : first;
    return compact.length <= 120 ? compact : '${compact.substring(0, 117)}…';
  }

  static String _autor(dynamic value) {
    var author = _preferit(value).replaceAll(RegExp(r'[\s,;:(]+$'), '').trim();
    final parts = author.split(',');
    if (parts.length == 2 &&
        parts.first.trim().isNotEmpty &&
        parts.last.trim().isNotEmpty) {
      author = '${parts.last.trim()} ${parts.first.trim()}';
    }
    return author;
  }

  static int _enter(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
