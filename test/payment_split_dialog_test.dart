import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/screens/cart_summary/widget/payment_split_dialog.dart';

// The phone test of step 13 (test 7, new price in cash): the order was created
// and the app went to the orders, but "Your order was created" was skipped,
// because the context of the summary was no longer mounted when the answer
// arrived. This screen reproduces that: the button that starts the purchase
// disappears while it waits for the server.
class _Purchase extends StatefulWidget {
  const _Purchase({required this.answer, required this.split});

  final Completer<void> answer;
  final PaymentSplit split;

  @override
  State<_Purchase> createState() => _PurchaseState();
}

class _PurchaseState extends State<_Purchase> {
  bool showButton = true;
  bool? buttonMountedAtAnswer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        if (showButton)
          Builder(
              builder: (buttonContext) => TextButton(
                  onPressed: () async {
                    // As _checkout: the navigator is kept before waiting.
                    final navigator = Navigator.of(buttonContext);
                    setState(() => showButton = false);
                    await widget.answer.future;
                    buttonMountedAtAnswer = buttonContext.mounted;
                    if (navigator.mounted) {
                      await showPaymentSplitDialog(
                          navigator.context, widget.split);
                    }
                  },
                  child: const Text('Pagar'))),
      ]),
    );
  }
}

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: home,
    );

void main() {
  testWidgets(
      'the dialog is shown although the screen that started the purchase is '
      'no longer mounted', (tester) async {
    final answer = Completer<void>();
    await tester.pumpWidget(_app(_Purchase(
        answer: answer,
        split: PaymentSplit(credit: 0, card: 0, cash: 31.25))));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pagar'));
    await tester.pump();
    expect(find.text('Pagar'), findsNothing);

    answer.complete();
    await tester.pumpAndSettle();

    final state = tester.state<_PurchaseState>(find.byType(_Purchase));
    // The situation of the phone: the context of the button was gone...
    expect(state.buttonMountedAtAnswer, isFalse);
    // ...and the dialog is shown anyway.
    expect(find.text('Tu pedido se creó'), findsOneWidget);
    expect(find.text('Pagas en efectivo al repartidor: 31.25 GTQ'),
        findsOneWidget);

    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.text('Tu pedido se creó'), findsNothing);
  });

  testWidgets('paid with credit: only the credit line', (tester) async {
    await tester.pumpWidget(_app(Builder(
        builder: (context) => Scaffold(
            body: TextButton(
                onPressed: () => showPaymentSplitDialog(context,
                    PaymentSplit(credit: 26.25, card: 0, cash: 0)),
                child: const Text('abrir'))))));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Tu pedido se creó'), findsOneWidget);
    expect(find.text('Pagado con tu crédito: 26.25 GTQ'), findsOneWidget);
    expect(find.textContaining('efectivo'), findsNothing);
    expect(find.textContaining('tarjeta'), findsNothing);
  });
}
