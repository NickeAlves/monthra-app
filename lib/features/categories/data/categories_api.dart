import 'package:monthra/core/network/api_body.dart';
import 'package:monthra/core/network/api_client.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'categories_api.g.dart';

@Riverpod(keepAlive: true)
CategoriesApi categoriesApi(Ref ref) =>
    CategoriesApi(ref.watch(apiClientProvider));

/// The category routes of the API (the OpenAPI's `categories` tag). Every
/// failure is an `ApiException`.
class CategoriesApi {
  const new(this._api);

  final ApiClient _api;

  static String _path(String id) => '/categories/${Uri.encodeComponent(id)}';

  static Category _category(Map<String, Object?>? data) =>
      readJson<Category>(data, Category.fromJson);

  /// Every category of the caller (at most 200); the first call creates
  /// the default ones. Default names come in the `Accept-Language`.
  Future<List<Category>> list() async {
    final response = await _api.get<Map<String, Object?>>('/categories');
    return readJson<List<Category>>(
      response.data,
      (json) => [
        for (final c in json['categories']! as List<Object?>)
          Category.fromJson(c! as Map<String, Object?>),
      ],
    );
  }

  /// Creates [draft] (the defaults are created first);
  /// `409 limit_reached` past [CategoryLimits.maxCategories].
  Future<Category> create(CategoryDraft draft) async {
    final response = await _api.post<Map<String, Object?>>(
      '/categories',
      data: draft.toJson(),
    );
    return _category(response.data);
  }

  /// Applies [changes]; the kind never changes.
  Future<Category> update(String id, CategoryChanges changes) async {
    final response = await _api.patch<Map<String, Object?>>(
      _path(id),
      data: changes.toJson(),
    );
    return _category(response.data);
  }

  /// Deletes a category for good, with its budgets in every month. One
  /// with transactions (or investment income) is `409 category_in_use`,
  /// one a recurrence names `409 used_by_recurrence`, unless [reassignTo]
  /// names another category of the same kind, which takes them first
  /// (`reassignTo: invalid` for an unknown one or itself, `kind_mismatch`
  /// for the other kind).
  Future<void> delete(String id, {String? reassignTo}) =>
      _api.delete<void>(_path(id), query: {'reassignTo': ?reassignTo});
}
