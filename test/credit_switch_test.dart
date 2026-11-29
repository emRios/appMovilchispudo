import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/screens/cart_summary/widget/credit_switch.dart';

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('in cash: shown off and disabled, with the reason',
      (tester) async {
    bool? changed;
    await tester.pumpWidget(_app(CreditSwitch(
        credit: 30,
        useCredit: true,
        typePayment: TypesPayment.cash,
        onChanged: (value) => changed = value)));
    await tester.pumpAndSettle();

    final Switch toggle = tester.widget(find.byType(Switch));
    expect(toggle.value, isFalse);
    expect(toggle.onChanged, isNull);
    expect(find.text('Usar mi crédito'), findsOneWidget);
    // The amount and the currency are joined by a space that does not break.
    expect(find.textContaining('Disponible: 30.00 GTQ'), findsOneWidget);
    expect(find.textContaining('El crédito no se usa al pagar en efectivo.'),
        findsOneWidget);

    await tester.tap(find.byType(Switch));
    expect(changed, isNull);
  });

  testWidgets('by card: on by default and it can be switched off',
      (tester) async {
    bool? changed;
    await tester.pumpWidget(_app(CreditSwitch(
        credit: 30,
        useCredit: true,
        typePayment: TypesPayment.money,
        onChanged: (value) => changed = value)));
    await tester.pumpAndSettle();

    final Switch toggle = tester.widget(find.byType(Switch));
    expect(toggle.value, isTrue);
    expect(find.textContaining('El crédito no se usa'), findsNothing);

    await tester.tap(find.byType(Switch));
    expect(changed, isFalse);
  });
}
