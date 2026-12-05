import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';
part 'category.g.dart';

/// Whether a category sorts expenses or income; it never changes.
enum CategoryKind {
  expense,
  income,

  /// A kind this build does not know yet.
  unknown,
}

/// A category of the caller (`GET /categories`, `Category` in the
/// OpenAPI).
@freezed
abstract class Category with _$Category {
  const factory({
    required String id,

    /// The owner's name, or the default's name in the caller's language
    /// until renamed.
    required String name,
    @JsonKey(unknownEnumValue: CategoryKind.unknown) required CategoryKind kind,

    /// A Lucide name in kebab case (`shopping-cart`).
    required String icon,

    /// `#RRGGBB`.
    required String color,

    /// The default category this one was created from, or null for the
    /// owner's own.
    required String? defaultKey,
  }) = _Category;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$CategoryFromJson(json);

  // The name may be personal data: never in a log (§6.6).
  @override
  String toString() => 'Category(id: $id, kind: ${kind.name})';
}

/// Bounds of the category fields (server `internal/domain/category.go` and
/// the categories use case).
abstract final class CategoryLimits {
  /// Characters of a name, after trimming.
  static const maxName = 50;

  /// Categories one person holds, the defaults included.
  static const maxCategories = 200;
}

/// A new category (`CategoryCreate` in the OpenAPI).
@immutable
final class CategoryDraft {
  const new({
    required this.name,
    required this.kind,
    required this.icon,
    required this.color,
  });

  final String name;
  final CategoryKind kind;
  final String icon;
  final String color;

  Map<String, Object?> toJson() => {
    'name': name,
    'kind': kind.name,
    'icon': icon,
    'color': color,
  };

  // The name may be personal data: never in a log (§6.6).
  @override
  String toString() => 'CategoryDraft(kind: ${kind.name})';
}

/// A change to a category (`CategoryPatch` in the OpenAPI): only what is
/// set goes out. The kind never changes. Naming a default category fixes
/// its name in every language.
@immutable
final class CategoryChanges {
  const new({this.name, this.icon, this.color});

  /// What the form's [name], [icon] and [color] change on [before]. A
  /// default category never renamed keeps following the reader's language
  /// while its shown name is not touched.
  factory between({
    required Category before,
    required String name,
    required String icon,
    required String color,
  }) => CategoryChanges(
    name: name == before.name ? null : name,
    icon: icon == before.icon ? null : icon,
    color: color.toUpperCase() == before.color.toUpperCase() ? null : color,
  );

  final String? name;
  final String? icon;
  final String? color;

  bool get isEmpty => name == null && icon == null && color == null;

  Map<String, Object?> toJson() => {
    'name': ?name,
    'icon': ?icon,
    'color': ?color,
  };

  @override
  String toString() => 'CategoryChanges(${toJson().keys.join(', ')})';
}
