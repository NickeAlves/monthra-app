import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/categories/data/categories_api.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'categories_provider.g.dart';

/// Every category of the signed-in person, oldest first (the defaults in
/// their curated order, then the person's own). Reset when the signed-in
/// person changes and read again after a write ([dataRevisionProvider]).
/// The server names the default categories in the language stored in the
/// profile (on signed-in routes it ignores `Accept-Language`), so the list
/// reads again when the profile's language changes, once
/// `PATCH /me/preferences` has answered: reading when the UI switches
/// would get the old names. Empty signed out.
@Riverpod(retry: noProviderRetry)
Future<List<Category>> categories(Ref ref) {
  final reader = ref.watch(
    authControllerProvider.select(
      (s) =>
          s is SignedIn ? (id: s.me.id, locale: s.me.preferences.locale) : null,
    ),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.categories]));
  if (reader == null) return Future.value(const []);
  return ref.watch(categoriesApiProvider).list();
}

/// The category writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: the
/// list alone, except for a deletion, which takes the category's budgets
/// along and may hand its records to another category.
@Riverpod(keepAlive: true)
CategoryWrites categoryWrites(Ref ref) => CategoryWrites(
  api: ref.watch(categoriesApiProvider),
  written: (changed) => ref.read(dataRevisionProvider.notifier).bump(changed),
);

final class CategoryWrites {
  const new({required this._api, required this._written});

  final CategoriesApi _api;
  final void Function(Set<DataSet> changed) _written;

  Future<Category> create(CategoryDraft draft) async {
    final category = await _api.create(draft);
    _written(const {DataSet.categories});
    return category;
  }

  Future<Category> update(String id, CategoryChanges changes) async {
    final category = await _api.update(id, changes);
    _written(const {DataSet.categories});
    return category;
  }

  Future<void> delete(String id, {String? reassignTo}) async {
    await _api.delete(id, reassignTo: reassignTo);
    _written({
      DataSet.categories,
      DataSet.budgets,
      if (reassignTo != null) ...{
        DataSet.transactions,
        DataSet.recurrences,
        DataSet.summary,
        DataSet.investments,
      },
    });
  }
}
