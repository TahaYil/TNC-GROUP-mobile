import 'package:material_ui/material_ui.dart';

import '../state/catalog_state.dart';
import 'cart_bottom_sheet.dart';

/// AppBar action button with live cart item count badge.
class CartActionButton extends StatelessWidget {
  const CartActionButton({
    super.key,
    required this.catalogState,
  });

  final CatalogState catalogState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalogState,
      builder: (context, _) {
        final count = catalogState.totalCartCount;
        return IconButton(
          tooltip: 'Sepet',
          onPressed: () {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => CartBottomSheet(catalogState: catalogState),
            );
          },
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            child: const Icon(Icons.shopping_bag_outlined),
          ),
        );
      },
    );
  }
}
