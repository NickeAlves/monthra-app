/// The colors a category may take in the app: the default categories'
/// colors (server `internal/domain/category_defaults.go`), by hue, then the
/// neutrals. A category keeps its color as `#RRGGBB`; the name of the value
/// is its key for an accessible name (`categoryColorName` in the ARB
/// files). Lists paint it through `CategoryDot.colorOf`, moved to 3:1 on
/// the page, and so does the picker.
enum CategoryColor {
  red('#EF4444'),
  orange('#F97316'),
  amber('#F59E0B'),
  brown('#B45309'),
  yellow('#EAB308'),
  lime('#84CC16'),
  green('#22C55E'),
  emerald('#10B981'),
  forest('#1E6B52'),
  teal('#14B8A6'),
  cyan('#06B6D4'),
  sky('#0EA5E9'),
  blue('#3B82F6'),
  indigo('#6366F1'),
  violet('#8B5CF6'),
  purple('#A855F7'),
  fuchsia('#D946EF'),
  pink('#EC4899'),
  rose('#F43F5E'),
  slate('#64748B'),
  stone('#78716C'),
  gray('#737373');

  new(this.hex);

  /// `#RRGGBB` in upper case, as the API answers it.
  final String hex;

  /// The palette color [hex] names (any case), or null for a color outside
  /// it (another client may store any `#RRGGBB`).
  static CategoryColor? of(String hex) {
    final upper = hex.toUpperCase();
    for (final color in values) {
      if (color.hex == upper) return color;
    }
    return null;
  }
}
