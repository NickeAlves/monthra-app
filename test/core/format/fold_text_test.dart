import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/format/fold_text.dart';

void main() {
  test('drops the accents and lowers the case, as the server folds', () {
    expect(foldText('Café'), 'cafe');
    expect(foldText('AÇÃO À VISTA'), 'acao a vista');
    expect(foldText('Ñandú'), 'nandu');
    expect(foldText('Łódź'), 'łodz');
    expect(foldText('İstanbul'), 'istanbul');
  });

  test('a mark written apart goes too', () {
    expect(foldText('café'), 'cafe');
  });

  test('letters with no decomposition stay, lower-cased', () {
    expect(foldText('Straße Øst'), 'straße øst');
    expect(foldText('ALUGUEL 2026'), 'aluguel 2026');
  });

  test('every accented Latin-1 and Latin Extended-A letter folds', () {
    const accented =
        'ÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝàáâãäåçèéêëìíîïñòóôõöùúûüýÿĀāĂăĄąĆć'
        'ĈĉĊċČčĎďĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĨĩĪīĬĭĮįİĴĵĶķĹĺĻļĽľŃńŅņŇňŌōŎŏŐőŔŕ'
        'ŖŗŘřŚśŜŝŞşŠšŢţŤťŨũŪūŬŭŮůŰűŲųŴŵŶŷŸŹźŻżŽž';
    final folded = foldText(accented);
    expect(folded.runes.length, accented.runes.length);
    expect(RegExp(r'^[a-z]+$').hasMatch(folded), isTrue, reason: folded);
  });
}
