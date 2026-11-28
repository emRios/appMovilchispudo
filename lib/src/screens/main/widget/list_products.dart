import 'package:flutter/material.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/provider/db_provider.dart';
import 'package:planck/src/screens/main/tab1_controller.dart';
import 'package:planck/src/screens/store/widget/info_product.dart';
import 'package:planck/src/widgets/add_to_cart.dart';
import 'package:planck/src/widgets/avatar_image.dart';
import 'package:planck/src/widgets/icon_cart/icon_cart_controller.dart';
import 'package:planck/src/widgets/product_added_cart.dart';
import 'package:provider/provider.dart';

class ListProducts extends StatelessWidget {
  final List<ProductModel> products;

  const ListProducts(this.products, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 150,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        itemBuilder: (BuildContext context, int index) {
          return _Product(products[index]);
        },
      ),
    );
  }
}

class _Product extends StatelessWidget {
  final ProductModel product;
  final double height = 150;

  const _Product(this.product);

  @override
  Widget build(BuildContext context) {
    final iconCartController = Provider.of<IconCartController>(context);
    final tab1Controller = Provider.of<Tab1Controller>(context, listen: false);
    final card = SizedBox(
      width: 340,
      height: height,
      child: Card(
        elevation: 2.0,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
        child: Row(
          children: <Widget>[
            AvatarImage(image: product.image),
            InfoProduct(height: height, product: product),
          ],
        ),
      ),
    );
    return Stack(
      children: <Widget>[
        card,
        product.isInCart ? const ProductAddedCart() : Container(),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
                splashColor: Colors.blueAccent.withOpacity(0.6),
                onTap: () async {
                  bool emptied = false;
                  if (!product.isInCart) {
                    // One company per cart: may ask to empty it first.
                    if (!await addProductToCart(context, product,
                        cartEmptied: () => emptied = true)) {
                      return;
                    }
                    product.isInCart = true;
                  } else {
                    await DBProvider.db.deleteProduct(product);
                    product.isInCart = false;
                  }
                  iconCartController.items =
                      await DBProvider.db.countProducts();
                  // The featured products of the other company are no longer
                  // in the cart.
                  if (emptied) await tab1Controller.refreshCartMarks();
                }),
          ),
        ),
      ],
    );
  }
}
