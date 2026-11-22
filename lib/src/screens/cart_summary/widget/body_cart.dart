import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/buy_cart_result.dart';
import 'package:planck/src/provider/db_provider.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_controller.dart';
import 'package:planck/src/screens/cart_summary/widget/company_products.dart';
import 'package:planck/src/screens/main/tab1_controller.dart';
import 'package:planck/src/screens/main/tab2_controller.dart';
import 'package:planck/src/screens/main/tab_main_controller.dart';
import 'package:planck/src/widgets/address_dropdown/address_dropdown.dart';
import 'package:planck/src/widgets/address_dropdown/address_dropdown_controller.dart';
import 'package:planck/src/widgets/icon_cart/icon_cart_controller.dart';
import 'package:planck/src/widgets/money_input.dart';
import 'package:planck/src/widgets/payment_dropdown/payment_dropdown.dart';
import 'package:planck/src/widgets/payment_dropdown/payment_dropdown_controller.dart';
import 'package:planck/src/widgets/primary_button.dart';
import 'package:provider/provider.dart';
import 'package:planck/src/services/pdfGenerator.dart';
//'.. ../../services/pdfGenerator.dart';

import '../../../models/confirmPayment_model.dart';

class BodyCart extends StatelessWidget {
  const BodyCart({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final paymentController = Provider.of<PaymentDropdownController>(context);
    final cartSummaryController = Provider.of<CartSummaryController>(context);
    final double width = MediaQuery.of(context).size.width;
    final s = S.of(context);
    final int deliveryCodeError = cartSummaryController.deliveryCodeError;

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: AddressDropdown(isScreenMain: false)),
        const SliverToBoxAdapter(child: PaymentDropdown()),
        if (cartSummaryController.money > 0)
          SliverToBoxAdapter(child: MoneyInput(cartSummaryController.money)),
        if (deliveryCodeError != CodeError.none)
          SliverToBoxAdapter(
              child: _notice(
                  deliveryCodeError == CodeError.noStoresAvailable
                      ? s.errNoStoresAvailable
                      : s.errUnknown)),
        if (cartSummaryController.hasOmittedStores)
          SliverToBoxAdapter(child: _notice(s.mSomeStoresClosed)),
        SliverToBoxAdapter(
            child: CompanyProducts(
                cartSummaryController: cartSummaryController, width: width)),
        SliverToBoxAdapter(
            child: _paymentMethodButton(
                context, paymentController, cartSummaryController)),
      ],
    );
  }

  Widget _notice(String message) {
    return Container(
      margin: const EdgeInsets.all(kDefaultPadding * .5),
      padding: const EdgeInsets.all(kDefaultPadding * .75),
      decoration: BoxDecoration(
        color: kErrorColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _paymentMethodButton(
      BuildContext context,
      PaymentDropdownController paymentController,
      CartSummaryController cartSummaryController) {
    double total = double.parse(
        cartSummaryController.total.toStringAsFixed(kCoinDecimals));
    // Without the delivery cost there is nothing that can be paid.
    final bool canPay =
        cartSummaryController.deliveryCodeError == CodeError.none;

    switch (paymentController.payment.type) {
      case TypesPayment.money:
        total = total - cartSummaryController.money;
        if (total < 0) total = 0;
        total = double.parse(total.toStringAsFixed(kCoinDecimals));

        return PrimaryButton(
          color: Theme.of(context).colorScheme.primary,
          text:
              "${S.of(context).bPay} ${total.toStringAsFixed(kCoinDecimals)} $kCoin",
          icon: Icons.credit_score_outlined,
          onPressed: canPay
              ? () {
                  _onPressedBuy(
                      context, paymentController, cartSummaryController, total);
                }
              : null,
        );

      case TypesPayment.cash:
        return PrimaryButton(
          color: Theme.of(context).colorScheme.primary,
          text:
              "${S.of(context).bPay} ${total.toStringAsFixed(kCoinDecimals)} $kCoin",
          icon: Icons.payments_outlined,
          onPressed: canPay
              ? () {
                  _onPressedBuy(
                      context, paymentController, cartSummaryController, total);
                }
              : null,
        );
      default:
        return PrimaryButton(
          color: Theme.of(context).colorScheme.primary,
          text:
              "${S.of(context).bPay} ${total.toStringAsFixed(kCoinDecimals)} $kCoin",
          onPressed: canPay
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    backgroundColor: kErrorColor,
                    content: Text(S.of(context).lselectPayment),
                  ));
                }
              : null,
        );
    }
  }

// void _onPressedBuy(
// 		BuildContext context,
// 		PaymentDropdownController paymentController,
// 		CartSummaryController cartSummaryController,
// 		double total) async {

// 	  // Validación inicial de productos
// 	  if (!_validateProducts(cartSummaryController) ||
// 		    !_validatePayment(paymentController, cartSummaryController, total)) {
// 		return;
// 	  }

// 	  // Cargar controladores necesarios
// 	  final controllers = _loadControllers(context);

// 	  // Validación de dirección
// 	  AddressModel? address = await DBProvider.db.loadAddress();

//     if (!context.mounted) return; // Verificación de montaje antes de usar el contexto

//     if (!_validateAddress(address, controllers['addressDropdownController'], context)) {
//         return;
//     }

// 	  ConfirmPaymentResponse confirmPaymentResponse;
// 	  // Procesar el pago si corresponde
// 	  if (paymentController.payment.type == TypesPayment.money && total >= kMinPurchaseAmountCard) {
// 		confirmPaymentResponse = await _processPayment(context, cartSummaryController, total);
// 		if (!confirmPaymentResponse.isPaymentSuccessful()) {
// 		  _showSnackbar(context, S.of(context).errUnknown);
// 		  return;
// 		}
// 	  }

// 	  // Confirmar compra
// 	  bool response = await cartSummaryController.buy(paymentController.payment.type, confirmPaymentResponse.traceId);
// 	  if (!response) {
// 		_showSnackbar(context, S.of(context).errUnknown);
// 		return;
// 	  }

// 	  // Actualizar estado y navegación
// 	  _finalizePurchase(context, controllers);
// 	}

//   bool _validateProducts(CartSummaryController cartSummaryController) {
// 	  return cartSummaryController.products.isNotEmpty;
// 	}

//   // Función para validar el tipo de pago y las condiciones
// 	bool _validatePayment(PaymentDropdownController paymentController, CartSummaryController cartSummaryController, double total) {
// 	  if (paymentController.payment.type == TypesPayment.cash && total <= 0) return false;
// 	  if (paymentController.payment.type == TypesPayment.money && (cartSummaryController.money <= 0 || total < kMinPurchaseAmountCard)) {
// 		return false;
// 	  }
// 	  return true;
// 	}

//   // Función para cargar controladores necesarios desde el contexto
// 	Map<String, dynamic> _loadControllers(BuildContext context) {
// 	  return {
// 		'iconCartController': Provider.of<IconCartController>(context, listen: false),
// 		'tabManController': Provider.of<TabManController>(context, listen: false),
// 		'tab1Controller': Provider.of<Tab1Controller>(context, listen: false),
// 		'tab2Controller': Provider.of<Tab2Controller>(context, listen: false),
// 		'addressDropdownController': Provider.of<AddressDropdownController>(context, listen: false)
// 	  };
// 	}

//   // Función para validar la dirección
// 	bool _validateAddress(AddressModel? address, AddressDropdownController addressDropdownController, BuildContext context) {
// 	  final scaffoldMessenger = ScaffoldMessenger.of(context);
// 	  final s = S.of(context);

// 	  if (address == null || address.id <= 0 || address.id != int.parse(addressDropdownController.dropdown.value.toString())) {
// 		_showSnackbar(context, s.bSelectAddress);
// 		return false;
// 	  }
// 	  return true;
// 	}

//   // Función para procesar el pago
// 	Future<ConfirmPaymentResponse> _processPayment(
// 		BuildContext context,
// 		CartSummaryController cartSummaryController,
// 		double total) async {

// 	  ConfirmPaymentResponse paymentResponse = await cartSummaryController.makePayment(context: context, money: total, currency: kCoin);
// 	  return paymentResponse;
// 	}

//   // Función para mostrar un mensaje en SnackBar
// 	void _showSnackbar(BuildContext context, String message) {
// 	  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// 		backgroundColor: kErrorColor,
// 		content: Text(message),
// 	  ));
// 	}

// // Función para finalizar la compra, actualizar estado y navegación
// 	void _finalizePurchase(BuildContext context, Map<String, dynamic> controllers) {
// 	  final navigator = Navigator.of(context);
// 	  controllers['tabManController'].currentScreen = 1;
// 	  controllers['tab1Controller'].load();
// 	  controllers['tab2Controller'].loadOrders();
// 	  controllers['iconCartController'].count();
// 	  navigator.popUntil((route) => route.isFirst);
// 	}

  _onPressedBuy(
      BuildContext context,
      PaymentDropdownController paymentController,
      CartSummaryController cartSummaryController,
      double total) async {
    ConfirmPaymentResponse confirmPaymentResponse = ConfirmPaymentResponse();

    final String? purchaseError = _purchaseError(
        context, cartSummaryController, paymentController, total);
    if (purchaseError != null) {
      _showSnackBar(ScaffoldMessenger.of(context), purchaseError);
      return;
    }

    paymentController.isPaymentSelected = false;

    // final scaffoldMessenger = ScaffoldMessenger.of(context);
    // final address = await _getAddress();

    // if (address == null || address.id <= 0) {
    //   _showSnackBar(scaffoldMessenger, S.of(context).bSelectAddress);
    //   return;
    // }

    final iconCartController =
        Provider.of<IconCartController>(context, listen: false);
    final tabManController =
        Provider.of<TabManController>(context, listen: false);
    final tab1Controller = Provider.of<Tab1Controller>(context, listen: false);
    final tab2Controller = Provider.of<Tab2Controller>(context, listen: false);
    final addressDropdownController =
        Provider.of<AddressDropdownController>(context, listen: false);
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final s = S.of(context);

    bool validAddres =
        await _validateAddress(addressDropdownController, context);

    if (!validAddres) {
      _showSnackBar(scaffoldMessenger, s.bSelectAddress);
      return;
    }

    // AddressModel? address = await DBProvider.db.loadAddress();

    // if (address == null || address.id <= 0) {
    //   scaffoldMessenger.showSnackBar(SnackBar(
    //       backgroundColor: kErrorColor, content: Text(s.bSelectAddress)));
    //   return;
    // }

    // if (address.id !=
    //     int.parse(addressDropdownController.dropdown.value.toString())) {
    //   scaffoldMessenger.showSnackBar(SnackBar(
    //       backgroundColor: kErrorColor, content: Text(s.bSelectAddress)));
    //   if (kDebugMode) {
    //     print('Serious error. Address does not correspond');
    //   }
    //   return;
    // }

    if (!await cartSummaryController.areStoresAvailable()) {
      _showSnackBar(scaffoldMessenger, s.mStoreClosedNoCharge);
      return;
    }

    // if (paymentController.payment.type == TypesPayment.money && total >= kMinPurchaseAmountCard)
    // {
    if (context.mounted) {
      confirmPaymentResponse = await cartSummaryController.makePayment(
          context: context, money: total, currency: kCoin);
    }

    if (!confirmPaymentResponse.success! ||
        !confirmPaymentResponse.isPaymentSuccessful()!) {
      scaffoldMessenger.showSnackBar(
          SnackBar(backgroundColor: kErrorColor, content: Text(s.errUnknown)));
      return;
    }
    // }

    BuyCartResult result = await cartSummaryController.buy(
        paymentController.payment.type, confirmPaymentResponse.traceId);

    // No order was created: the cart is kept. With 6002 the server did not
    // touch the balance, so the card charge is voided.
    if (result.created == 0) {
      if (result.isStoreClosed) {
        bool voided = await cartSummaryController.cancelPayment();
        _showSnackBar(scaffoldMessenger,
            '${s.errStoreClosedOrder} ${voided ? s.mChargeVoided : s.mChargeNotVoided}');
      } else {
        _showSnackBar(scaffoldMessenger, s.errUnknown);
      }
      return;
    }

    // Some orders were created: the charge is not voided, the amount of the
    // rejected ones stays in the balance and only their products stay in the cart.
    if (result.failed > 0) {
      _showSnackBar(
          scaffoldMessenger,
          result.isStoreClosed
              ? '${s.errStoreClosedOrder} ${s.mPartialAmountInBalance}'
              : s.errUnknown);
    }

    navigator.popUntil((route) => route.isFirst);

    tabManController.currentScreen = 1;

    tab1Controller.load();
    tab2Controller.loadOrders();
    iconCartController.count();

    paymentController.isPaymentSelected = false;
  }

  // Returns why the purchase cannot be made, or null when it can.
  String? _purchaseError(
      BuildContext context,
      CartSummaryController cartSummaryController,
      PaymentDropdownController paymentController,
      double total) {
    final s = S.of(context);
    if (cartSummaryController.products.isEmpty ||
        cartSummaryController.summaries.isEmpty) {
      return s.mNothingToPay;
    }

    if (paymentController.payment.type == TypesPayment.cash && total <= 0) {
      return s.mNothingToPay;
    }

    if (paymentController.payment.type == TypesPayment.money) {
      if (cartSummaryController.money <= 0 && total <= 0) {
        return s.mNothingToPay;
      }
      if (total > 0 && total < kMinPurchaseAmountCard) {
        return s.errMinPurchaseAmountCard(kMinPurchaseAmountCard, kCoin);
      }
    }

    return null;
  }

  // Future<AddressModel?> _getAddress() async {
  //   return await DBProvider.db.loadAddress();
  // }

  void _showSnackBar(ScaffoldMessengerState scaffoldMessenger, String message) {
    scaffoldMessenger.showSnackBar(SnackBar(
      backgroundColor: kErrorColor,
      content: Text(message),
      duration: const Duration(seconds: 12),
    ));
  }

  Future<bool> _validateAddress(
      AddressDropdownController addressDropdownController,
      BuildContext context) async {
    AddressModel? address = await DBProvider.db.loadAddress();
    if (address == null ||
        address.id <= 0 ||
        address.id !=
            int.parse(addressDropdownController.dropdown.value.toString())) {
      return false;
    }
    return true;
  }
}

// _onPressedBuy(
//       BuildContext context,
//       PaymentDropdownController paymentController,
//       CartSummaryController cartSummaryController,
//       double total) async
//   {
//     ConfirmPaymentResponse confirmPaymentResponse = ConfirmPaymentResponse();

//     if (cartSummaryController.products.isEmpty) {
//       return;
//     }

//     if (paymentController.payment.type == TypesPayment.cash && total <= 0) {
//       return;
//     }

//     if (paymentController.payment.type == TypesPayment.money) {
//       if (cartSummaryController.money <= 0 && total <= 0) {
//         return;
//       }

//       if (total > 0 && total < kMinPurchaseAmountCard) {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//           backgroundColor: kErrorColor,
//           duration: const Duration(seconds: 12),
//           content: Text(S
//               .of(context)
//               .errMinPurchaseAmountCard(kMinPurchaseAmountCard, kCoin)),
//         ));
//         return;
//       }
//     }

//     paymentController.isPaymentSelected = false;

//     final iconCartController = Provider.of<IconCartController>(context, listen: false);
//     final tabManController = Provider.of<TabManController>(context, listen: false);
//     final tab1Controller = Provider.of<Tab1Controller>(context, listen: false);
//     final tab2Controller = Provider.of<Tab2Controller>(context, listen: false);
//     final addressDropdownController = Provider.of<AddressDropdownController>(context, listen: false);
//     final navigator = Navigator.of(context);
//     final scaffoldMessenger = ScaffoldMessenger.of(context);
//     final s = S.of(context);

//     AddressModel? address = await DBProvider.db.loadAddress();

//     if (address == null || address.id <= 0) {
//       scaffoldMessenger.showSnackBar(SnackBar(
//           backgroundColor: kErrorColor, content: Text(s.bSelectAddress)));
//       return;
//     }

//     if (address.id !=
//         int.parse(addressDropdownController.dropdown.value.toString())) {
//       scaffoldMessenger.showSnackBar(SnackBar(backgroundColor: kErrorColor, content: Text(s.bSelectAddress)));
//       if (kDebugMode) {
//         print('Serious error. Address does not correspond');
//       }
//       return;
//     }

//     if (paymentController.payment.type == TypesPayment.money &&
//         total >= kMinPurchaseAmountCard) {
//       if (context.mounted) {
//         confirmPaymentResponse = await cartSummaryController.makePayment(
//             context: context, money: total, currency: kCoin);
//       }

//       if (!confirmPaymentResponse.success! ||
//           !confirmPaymentResponse.isPaymentSuccessful()!) {
//         scaffoldMessenger.showSnackBar(SnackBar(
//             backgroundColor: kErrorColor, content: Text(s.errUnknown)));
//         return;
//       }
//     }

//     bool response = await cartSummaryController.buy(
//         paymentController.payment.type, confirmPaymentResponse.traceId);

//     if (!response) {
//       scaffoldMessenger.showSnackBar(
//           SnackBar(backgroundColor: kErrorColor, content: Text(s.errUnknown)));
//       return;
//     }

//     navigator.popUntil((route) => route.isFirst);

//     tabManController.currentScreen = 1;

//     tab1Controller.load();
//     tab2Controller.loadOrders();
//     iconCartController.count();

//     paymentController.isPaymentSelected = false;
//   }
