import 'package:flutter_modular/flutter_modular.dart';

import 'catalog_details_page.dart';
import 'catalog_page.dart';

/// Feature module mounted at `/catalog` inside `/guide`.
///
/// Demonstrates dynamic path params (`:id`), query strings (`?currency=USD`),
/// and nested child routes rendered inside a child [RouterOutlet].
final Module catalogModule = createModule(
  path: '/catalog',
  register: (c) {
    c.route(
      '/:id',
      child: (ctx, state) => CatalogPage(routeState: state),
      children: (c) {
        c.route(
          '/details',
          transition: TransitionType.fade,
          child: (ctx, state) =>
              CatalogDetailsPage(itemId: state.params['id'] ?? '1'),
        );
      },
    );
  },
);
