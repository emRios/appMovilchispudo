import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_controller.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_screen.dart';
import 'package:planck/src/screens/cart_summary/widget/payment_in_doubt_dialog.dart';

// Pieces of the summary for the payment with a card (step 14, WI-031).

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

Widget _opener(int? orderId) => Scaffold(
    body: Builder(
        builder: (context) => TextButton(
            onPressed: () => showPaymentInDoubtDialog(context, orderId),
            child: const Text('abrir'))));

void main() {
  group('payment in doubt', () {
    testWidgets('says the order number, that an administrator reviews it and '
        'not to pay again', (tester) async {
      await tester.pumpWidget(_app(_opener(41)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      expect(find.text('No sabemos si se cobró tu pago'), findsOneWidget);
      expect(
          find.text('No sabemos si se cobró el pago del pedido 41. Un '
              'administrador lo revisará. No vuelvas a pagar este pedido.'),
          findsOneWidget);
      // No way to pay it again from the dialog: only "Accept".
      expect(find.byType(TextButton), findsNWidgets(2));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      expect(find.text('No sabemos si se cobró tu pago'), findsNothing);
    });

    testWidgets('without the order number it still says not to pay again',
        (tester) async {
      await tester.pumpWidget(_app(_opener(null)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      expect(
          find.text('No sabemos si se cobró tu pago con tarjeta. Un '
              'administrador lo revisará. No vuelvas a pagar.'),
          findsOneWidget);
    });

    testWidgets('it cannot be closed by tapping outside', (tester) async {
      await tester.pumpWidget(_app(_opener(41)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('No sabemos si se cobró tu pago'), findsOneWidget);
    });
  });

  group('the wait of the summary', () {
    testWidgets('charging the card: it may take minutes, do not close the app',
        (tester) async {
      await tester.pumpWidget(_app(const Scaffold(
          body: Center(child: CardWaitIndicator(cardWait: CardWait.charging)))));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
          find.text('Procesando el pago con tarjeta. Puede tardar hasta 3 '
              'minutos; no cierres la app.'),
          findsOneWidget);
    });

    testWidgets('asking for the previous payment: says so', (tester) async {
      await tester.pumpWidget(_app(const Scaffold(
          body: Center(child: CardWaitIndicator(cardWait: CardWait.checking)))));

      expect(find.text('Consultando cómo terminó tu pago anterior con tarjeta…'),
          findsOneWidget);
    });

    testWidgets('any other wait: only the spinner', (tester) async {
      await tester.pumpWidget(_app(const Scaffold(
          body: Center(child: CardWaitIndicator(cardWait: CardWait.none)))));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });
  });
}
