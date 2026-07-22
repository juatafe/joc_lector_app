abstract final class ReviewPrivacyService {
  static final _patterns = <String, RegExp>{
    'un correu electrònic': RegExp(
      r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
      caseSensitive: false,
    ),
    'un telèfon': RegExp(r'(?<!\d)(?:\+?34[ .-]?)?(?:\d[ .-]?){9}(?!\d)'),
    'una URL': RegExp(r'\b(?:https?://|www\.)\S+', caseSensitive: false),
    'un usuari de xarxa social': RegExp(
      r'(?<!\w)@[A-Z0-9_.]{2,30}\b',
      caseSensitive: false,
    ),
    'un possible codi d’accés': RegExp(
      r'\b(?=[A-Z0-9-]{6,16}\b)(?=.*[A-Z])(?=.*\d)[A-Z0-9-]+\b',
    ),
  };

  static List<String> detect(String text) => [
    for (final entry in _patterns.entries)
      if (entry.value.hasMatch(text)) entry.key,
  ];
}
