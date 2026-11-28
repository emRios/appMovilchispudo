import 'package:flutter/material.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/provider/db_provider.dart';

// The cart has the products of a single company. Adding a product of another
// company asks first whether to empty the cart and start a new one.
// Returns true when the product was added; [cartEmptied] is called when the
// products of the other company left the cart.
Future<bool> addProductToCart(BuildContext context, ProductModel product,
    {VoidCallback? cartEmptied}) async {
  final List<ProductModel> cart = await DBProvider.db.loadProducts();
  final int index =
      cart.indexWhere((inCart) => inCart.companyId != product.companyId);
  if (index >= 0) {
    bool accepted = false;
    if (context.mounted) {
      accepted = await _confirmEmptyCart(context, cart[index].companyName);
    }
    if (!accepted) return false;
    await DBProvider.db.deleteAllProduct();
    cartEmptied?.call();
  }
  await DBProvider.db.createProduct(product);
  return true;
}

Future<bool> _confirmEmptyCart(BuildContext context, String companyName) async {
  final s = S.of(context);
  final bool? accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(s.mOtherCompanyInCart(companyName)),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.bCancel)),
        TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.bEmptyAndAdd)),
      ],
    ),
  );
  return accepted == true;
}
