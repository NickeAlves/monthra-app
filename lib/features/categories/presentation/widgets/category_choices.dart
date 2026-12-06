import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/features/categories/data/models/category.dart';

/// [categories] as the choices of a `SelectField`: each one's icon and
/// name.
List<SelectChoice> categoryChoices(Iterable<Category> categories) => [
  for (final category in categories)
    (
      id: category.id,
      child: SelectChoiceRow(
        icon: CategoryIcons.resolve(category.icon),
        text: category.name,
      ),
    ),
];
