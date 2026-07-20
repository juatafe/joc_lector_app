import '../models/repte_lector.dart';

class BingoConditionPresenter {
  static String text(BingoCasellaRepte cell) {
    if (cell.instruccio.trim().isNotEmpty) return cell.instruccio.trim();
    final value = cell.valorCondicio.trim();
    switch (cell.tipusCondicio) {
      case 'book':
        return cell.llibres.isNotEmpty &&
                cell.llibres.first.titol.trim().isNotEmpty
            ? cell.llibres.first.titol.trim()
            : cell.titol;
      case 'genre':
        return 'Llig un llibre de gènere ${value.toLowerCase()}.';
      case 'author':
        return 'Llig un llibre d’autoria de $value.';
      case 'language':
        const labels = {
          'val': 'valencià',
          'ca': 'català',
          'es': 'castellà',
          'en': 'anglés',
          'fr': 'francés',
        };
        return 'Llig un llibre en ${labels[value] ?? value}.';
      case 'min_pages':
        return 'Llig un llibre de $value pàgines o més.';
      case 'comic':
        return 'Llig un còmic.';
      case 'poetry':
        return 'Llig un llibre de poesia.';
      case 'recommendation':
        return value == 'classmate'
            ? 'Llig un llibre recomanat per un company o companya.'
            : 'Llig un llibre recomanat per un professor o professora.';
      default:
        return value.isNotEmpty ? value : cell.titol;
    }
  }
}
