import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_controller.dart';
import 'package:planck/src/screens/cart_summary/widget/body_cart.dart';
import 'package:planck/src/widgets/modal_progress_hud.dart';
import 'package:provider/provider.dart';

class CartSummaryScreen extends StatelessWidget {
  const CartSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CartSummaryController>.value(
      value: CartSummaryController(),
      child: Consumer<CartSummaryController>(
        builder: (context, cartSummaryController, child) => WillPopScope(
          // While a payment goes on (a card can take minutes) the customer
          // cannot leave the summary: its answer is shown here.
          onWillPop: () async => !cartSummaryController.paying,
          child: Scaffold(
            appBar: AppBar(
              title: Text(S.of(context).tCartSummary),
            ),
            body: ModalProgressHUD(
              inAsyncCall: cartSummaryController.inAsyncCall,
              progressIndicator:
                  CardWaitIndicator(cardWait: cartSummaryController.cardWait),
              child: const BodyCart(),
            ),
            // Fixed at the bottom, outside the part that scrolls.
            bottomNavigationBar: const PayBar(),
          ),
        ),
      ),
    );
  }
}

// The loading of the summary. Charging a card, or asking for the result of
// the previous purchase with a card, can take minutes: it says so.
class CardWaitIndicator extends StatelessWidget {
  const CardWaitIndicator({Key? key, required this.cardWait}) : super(key: key);

  final CardWait cardWait;

  @override
  Widget build(BuildContext context) {
    if (cardWait == CardWait.none) return const CircularProgressIndicator();
    final s = S.of(context);
    return Card(
      margin: const EdgeInsets.all(kDefaultPadding * 1.5),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: kDefaultPadding),
            Text(
              cardWait == CardWait.charging
                  ? s.mChargingCard
                  : s.mCheckingPreviousCardPayment,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
