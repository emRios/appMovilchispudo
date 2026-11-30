import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/screens/cart_summary/widget/payment_split_dialog.dart';
import 'package:planck/src/services/pdfGenerator.dart';

// Receipt of the card charge (step 14, WI-031): all of it from the receipt
// of the server (contract of step 12).

final DateTime _chargedAt = DateTime.utc(2026, 11, 29, 18, 20, 31, 512);

CardReceipt _receipt() => CardReceipt(
    traceNumber: '900061',
    referenceNumber: '555555555555',
    authorizationCode: '666666',
    amount: 16.25,
    cardLast4: '0002',
    chargedAt: _chargedAt,
    affiliation: '20240528',
    terminal: '28052024');

CheckoutResponse _created({CardReceipt? receipt}) => CheckoutResponse(
    orderId: 41,
    paymentSplit: PaymentSplit(credit: 10, card: 16.25, cash: 0),
    receipt: receipt);

// The receipt says the hour in local time, not in universal time.
final String _localDate = formatChargedAt(_chargedAt);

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

Widget _opener(CheckoutResponse response,
        Future<void> Function(CardReceipt, int?)? save) =>
    Scaffold(
        body: Builder(
            builder: (context) => TextButton(
                onPressed: () => showCheckoutCreatedDialog(context, response,
                    saveReceipt: save),
                child: const Text('abrir'))));

void main() {
  group('dialog of the approved payment', () {
    testWidgets('shows every field of the receipt and the credit used',
        (tester) async {
      await tester
          .pumpWidget(_app(_opener(_created(receipt: _receipt()), null)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      expect(find.text('Pago aprobado'), findsOneWidget);
      for (final text in [
        'Pedido: 41',
        'Pagado con tu crédito: 10.00 GTQ',
        'Cobrado a tu tarjeta: 16.25 GTQ',
        'Tarjeta: **** 0002',
        'Número de autorización: 666666',
        'Número de referencia: 555555555555',
        'Número de auditoría: 900061',
        'Fecha y hora: $_localDate',
        'Afiliación del comercio: 20240528',
        'Terminal: 28052024',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('download: saves the receipt of the server and says so',
        (tester) async {
      CardReceipt? saved;
      int? savedOrder;
      await tester.pumpWidget(_app(_opener(_created(receipt: _receipt()),
          (receipt, orderId) async {
        saved = receipt;
        savedOrder = orderId;
      })));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descargar comprobante'));
      await tester.pumpAndSettle();

      expect(saved!.traceNumber, '900061');
      expect(savedOrder, 41);
      expect(find.text('El comprobante se guardó en Descargas.'),
          findsOneWidget);
      // The dialog stays open until "Accept".
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      expect(find.text('Pago aprobado'), findsNothing);
    });

    testWidgets('download that fails: says so and the dialog stays',
        (tester) async {
      await tester.pumpWidget(_app(_opener(_created(receipt: _receipt()),
          (receipt, orderId) async => throw Exception('no folder'))));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descargar comprobante'));
      await tester.pumpAndSettle();

      expect(find.text('No se pudo guardar el comprobante.'), findsOneWidget);
      expect(find.text('Pago aprobado'), findsOneWidget);
    });

    testWidgets('created without receipt: how it is paid, no receipt',
        (tester) async {
      await tester.pumpWidget(_app(_opener(_created(), null)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      expect(find.text('Tu pedido se creó'), findsOneWidget);
      expect(find.text('Pago aprobado'), findsNothing);
      expect(find.text('Descargar comprobante'), findsNothing);
    });
  });

  group('lines of the PDF receipt', () {
    test('the date is shown in the local time of the phone', () {
      final DateTime local = _chargedAt.toLocal();
      String two(int n) => n.toString().padLeft(2, '0');
      expect(
          _localDate,
          '${two(local.day)}/${two(local.month)}/${local.year} '
          '${two(local.hour)}:${two(local.minute)}:${two(local.second)}');
    });

    test('only data of the server, the date in local time', () {
      final lines = cardReceiptLines(_receipt(), orderId: 41);
      final Map<String, String> byLabel = {
        for (final line in lines) line.key: line.value
      };

      expect(byLabel, {
        'Pedido': '41',
        'Fecha y hora': _localDate,
        'Monto cobrado a la tarjeta': 'GTQ 16.25',
        'Tarjeta': 'XXXX-XXXX-XXXX-0002',
        'Número de autorización': '666666',
        'Número de referencia': '555555555555',
        'Número de auditoría': '900061',
        'Afiliación del comercio': '20240528',
        'Terminal': '28052024',
      });
    });

    test('the affiliation is the one of the server, not a fixed one', () {
      final receipt = _receipt()..affiliation = '11112222';
      final lines = cardReceiptLines(receipt);
      expect(lines.firstWhere((l) => l.key == 'Afiliación del comercio').value,
          '11112222');
    });

    test('no card holder and no order line without an order number', () {
      final lines = cardReceiptLines(_receipt());
      expect(lines.any((l) => l.key == 'Pedido'), isFalse);
      expect(
          lines.any((l) => l.key.contains('Tarjetahabiente') ||
              l.key.contains('titular')),
          isFalse);
    });
  });
}
