/// [text] as the server's text search compares it (`domain.FoldText` in
/// monthra-server): the accents off and in lower case, so "cafe" finds
/// "Café". The server decomposes (NFD) and drops every combining mark;
/// Dart has no normalization, so this folds the precomposed Latin letters
/// (Latin-1 Supplement and Latin Extended-A, the ones with a canonical
/// decomposition) through a table and drops the combining diacritical
/// marks (U+0300-U+036F) written apart. Other scripts are only lower-cased.
String foldText(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0x300 && rune <= 0x36F) continue;
    out.write(_folded[rune] ?? String.fromCharCode(rune));
  }
  return out.toString().toLowerCase();
}

const _from =
    'ÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝàáâãäåçèéêëìíîïñòóôõöùúûüýÿĀāĂăĄąĆćĈĉĊċČčĎď'
    'ĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĨĩĪīĬĭĮįİĴĵĶķĹĺĻļĽľŃńŅņŇňŌōŎŏŐőŔŕŖŗŘřŚśŜŝŞşŠšŢţŤť'
    'ŨũŪūŬŭŮůŰűŲųŴŵŶŷŸŹźŻżŽž';
const _to =
    'AAAAAACEEEEIIIINOOOOOUUUUYaaaaaaceeeeiiiinooooouuuuyyAaAaAaCcCcCcCcDd'
    'EeEeEeEeEeGgGgGgGgHhIiIiIiIiIJjKkLlLlLlNnNnNnOoOoOoRrRrRrSsSsSsSsTtTt'
    'UuUuUuUuUuUuWwYyYZzZzZz';

final Map<int, String> _folded = {
  for (var i = 0; i < _from.length; i++) _from.codeUnitAt(i): _to[i],
};
