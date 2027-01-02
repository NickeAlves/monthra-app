// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every category of the signed-in person, oldest first (the defaults in
/// their curated order, then the person's own). Reset when the signed-in
/// person changes and read again after a write ([dataRevisionProvider]).
/// The server names the default categories in the language stored in the
/// profile (on signed-in routes it ignores `Accept-Language`), so the list
/// reads again when the profile's language changes, once
/// `PATCH /me/preferences` has answered: reading when the UI switches
/// would get the old names. Empty signed out.

@ProviderFor(categories)
final categoriesProvider = CategoriesProvider._();

/// Every category of the signed-in person, oldest first (the defaults in
/// their curated order, then the person's own). Reset when the signed-in
/// person changes and read again after a write ([dataRevisionProvider]).
/// The server names the default categories in the language stored in the
/// profile (on signed-in routes it ignores `Accept-Language`), so the list
/// reads again when the profile's language changes, once
/// `PATCH /me/preferences` has answered: reading when the UI switches
/// would get the old names. Empty signed out.

final class CategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Category>>,
          List<Category>,
          FutureOr<List<Category>>
        >
    with $FutureModifier<List<Category>>, $FutureProvider<List<Category>> {
  /// Every category of the signed-in person, oldest first (the defaults in
  /// their curated order, then the person's own). Reset when the signed-in
  /// person changes and read again after a write ([dataRevisionProvider]).
  /// The server names the default categories in the language stored in the
  /// profile (on signed-in routes it ignores `Accept-Language`), so the list
  /// reads again when the profile's language changes, once
  /// `PATCH /me/preferences` has answered: reading when the UI switches
  /// would get the old names. Empty signed out.
  CategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noProviderRetry,
        name: r'categoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Category>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Category>> create(Ref ref) {
    return categories(ref);
  }
}

String _$categoriesHash() => r'98be62569eeb31ff10a16752f5fac797d9a59fe2';

/// The category writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: the
/// list alone, except for a deletion, which takes the category's budgets
/// along and may hand its records to another category.

@ProviderFor(categoryWrites)
final categoryWritesProvider = CategoryWritesProvider._();

/// The category writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: the
/// list alone, except for a deletion, which takes the category's budgets
/// along and may hand its records to another category.

final class CategoryWritesProvider
    extends $FunctionalProvider<CategoryWrites, CategoryWrites, CategoryWrites>
    with $Provider<CategoryWrites> {
  /// The category writes of the screens. Each one tells the readers
  /// ([dataRevisionProvider]) what it changed once the server answered: the
  /// list alone, except for a deletion, which takes the category's budgets
  /// along and may hand its records to another category.
  CategoryWritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoryWritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryWritesHash();

  @$internal
  @override
  $ProviderElement<CategoryWrites> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CategoryWrites create(Ref ref) {
    return categoryWrites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryWrites value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryWrites>(value),
    );
  }
}

String _$categoryWritesHash() => r'48be32f65d99f650a5b13d7b35824d75c1d97326';
