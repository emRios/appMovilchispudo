import 'package:flutter/material.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/provider/preferences_provider.dart';
import 'package:planck/src/screens/cart/cart_controller.dart';
import 'package:planck/src/screens/cart/widget/cart_body.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_screen.dart';
import 'package:planck/src/screens/login/login_screen.dart';
import 'package:planck/src/widgets/icon_cart/icon_cart_controller.dart';
import 'package:planck/src/widgets/image_is_empty.dart';
import 'package:planck/src/widgets/secondary_button.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatelessWidget {
  CartScreen({super.key});

  final pref = PreferencesProvider();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CartController>.value(
      value: CartController(),
      child: Scaffold(
        appBar: AppBar(title: Text(S.of(context).tMyOrder)),
        body: Consumer<CartController>(
          builder: (context, cartController, child) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              cartController.products.isEmpty
                  ? const ImageIsEmpty('assets/screen/cart.png', message: '')
                  : Expanded(
                      child: CartBody(products: cartController.products)),
              cartController.products.isEmpty
                  ? Container()
                  : SecondaryButton(
                      color: Theme.of(context).colorScheme.secondary,
                      text: S.of(context).bContinue,
                      onPressed: () {
                        if (cartController.products.length <= 0) return;
                        FocusScope.of(context).requestFocus(FocusNode());
                        if (pref.isAuth) {
                          final iconCartController =
                              Provider.of<IconCartController>(context,
                                  listen: false);
                          // The summary may remove products that can no
                          // longer be sold: the cart is loaded again.
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const CartSummaryScreen())).then((_) {
                            cartController.loadProducts();
                            iconCartController.count();
                          });
                        } else {
                          Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (context) => const LoginScreen()),
                              (Route<dynamic> route) {
                            return false;
                          });
                        }
                      },
                    )
            ],
          ),
        ),
      ),
    );
  }
}
