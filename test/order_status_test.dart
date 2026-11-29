import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planck/constants/status_constant.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/common/status_label.dart';
import 'package:planck/src/models/order_model.dart';
import 'package:planck/src/screens/order/widget/floating_head.dart';

// Order as GET client/market/order/:id returns it since the server's step 5
// (../appServerchispudo/docs/Chispudo_Contrato_Cancelacion_Repartidor_Paso5.md).
Map<String, dynamic> _orderJson({
  int status = StatusOrder.started,
  Map<String, dynamic>? deliveryman,
  String createdAt = '2026-11-28T19:06:08.956Z',
  String? availableAt = '2026-11-28T19:06:08.956Z',
}) {
  final json = <String, dynamic>{
    "id": 29,
    "note": "",
    "address": "Cerca de la tienda de prueba 20",
    "status": status,
    "products": [
      {
        "id": 26,
        "name": "Producto Prueba",
        "description": "",
        "price": 25,
        "image": "",
        "number": 1,
        "total": 25
      }
    ],
    "deliveryFee": 1.25,
    "total": 26.25,
    "location": {"x": 14.6405, "y": -90.5105},
    "createdAt": createdAt,
    "store": {
      "id": 20,
      "name": "Tienda Prueba Ubicacion 02",
      "address": "",
      "location": {"x": 14.64, "y": -90.51},
      "company": {"image": "", "marker": ""}
    },
    "notificationsClient": 0,
    "payment": 5001,
    "deliveryman": deliveryman,
  };
  if (availableAt != null) json["availableAt"] = availableAt;
  return json;
}

const _deliveryman = {"id": 10, "fullName": "Prueba Repartidor", "image": ""};

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
      builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: textScale),
          child: app!),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        S.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      locale: const Locale('es'),
      home: Scaffold(body: Stack(children: [child])),
    );

void main() {
  setUpAll(() async {
    await S.load(const Locale('es'));
  });

  group('OrderModel', () {
    test('sin repartidor no se inventa uno', () {
      final order = OrderModel.fromJson(_orderJson());
      expect(order.deliveryman, isNull);
      expect(order.hasDeliveryman, isFalse);
    });

    test('con repartidor lee sus datos', () {
      final order = OrderModel.fromJson(
          _orderJson(status: StatusOrder.assigned, deliveryman: _deliveryman));
      expect(order.deliveryman!.id, 10);
      expect(order.deliveryman!.fullName, 'Prueba Repartidor');
    });

    test('pedido nuevo: disponible desde igual a la creación, no devuelto', () {
      final order = OrderModel.fromJson(_orderJson());
      expect(order.isReturnedByDeliveryman, isFalse);
    });

    test('pedido devuelto: disponible desde posterior a la creación', () {
      final order = OrderModel.fromJson(
          _orderJson(availableAt: '2026-11-28T19:26:48.373Z'));
      expect(order.isReturnedByDeliveryman, isTrue);
    });

    test('sin disponible desde (servidor antiguo) no se da por devuelto', () {
      final order = OrderModel.fromJson(_orderJson(availableAt: null));
      expect(order.availableAt, isNull);
      expect(order.isReturnedByDeliveryman, isFalse);
    });

    test('asignado de nuevo tras devolverse: ya no está devuelto', () {
      final order = OrderModel.fromJson(_orderJson(
          status: StatusOrder.assigned,
          deliveryman: _deliveryman,
          availableAt: '2026-11-28T19:26:48.373Z'));
      expect(order.isReturnedByDeliveryman, isFalse);
    });

    test('la copia del controlador conserva repartidor vacío y fecha', () {
      final order = OrderModel.fromJson(
          _orderJson(availableAt: '2026-11-28T19:26:48.373Z'));
      final copy = OrderModel.fromJson(order.toJson());
      expect(copy.deliveryman, isNull);
      expect(copy.availableAt, order.availableAt);
      expect(copy.isReturnedByDeliveryman, isTrue);
    });
  });

  group('texto del estado para el cliente', () {
    test('pedido nuevo: el restaurante está preparando', () {
      expect(clientOrderStatusLabel(OrderModel.fromJson(_orderJson())),
          '👨🏼‍🍳 El restaurante está preparando tu pedido');
    });

    test('pedido devuelto: buscando otro repartidor', () {
      expect(
          clientOrderStatusLabel(OrderModel.fromJson(
              _orderJson(availableAt: '2026-11-28T19:26:48.373Z'))),
          '🔎 Buscando otro repartidor');
    });

    test('aviso de cambio de estado con estado 1', () {
      expect(statusOrderLabel(StatusOrder.started, returnedByDeliveryman: true),
          '🔎 Buscando otro repartidor');
    });

    test('la tienda no cambia: estado 1 sin más datos', () {
      expect(statusOrderLabel(StatusOrder.started),
          '👨🏼‍🍳 El restaurante está preparando tu pedido');
    });
  });

  group('cabecera del pedido', () {
    testWidgets('pedido nuevo: sin repartidor ni «Orden a cargo de»',
        (tester) async {
      await tester.pumpWidget(_app(FloatingHead(
          order: OrderModel.fromJson(_orderJson()), onTap: () {})));
      expect(find.textContaining('Orden a cargo de'), findsNothing);
      expect(find.text('👨🏼‍🍳 El restaurante está preparando tu pedido'),
          findsOneWidget);
      expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    });

    testWidgets('pedido devuelto: buscando otro repartidor', (tester) async {
      await tester.pumpWidget(_app(FloatingHead(
          order: OrderModel.fromJson(
              _orderJson(availableAt: '2026-11-28T19:26:48.373Z')),
          onTap: () {})));
      expect(find.textContaining('Orden a cargo de'), findsNothing);
      expect(find.text('🔎 Buscando otro repartidor'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('con repartidor: su nombre', (tester) async {
      await tester.pumpWidget(_app(FloatingHead(
          order: OrderModel.fromJson(_orderJson(
              status: StatusOrder.assigned, deliveryman: _deliveryman)),
          onTap: () {})));
      expect(find.text('Orden a cargo de'), findsOneWidget);
      expect(find.text('Prueba Repartidor'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsNothing);
    });

    testWidgets('textos oscuros sobre el fondo blanco, también con tema oscuro',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          S.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
            body: Stack(children: [
          FloatingHead(
              order: OrderModel.fromJson(_orderJson(
                  status: StatusOrder.assigned, deliveryman: _deliveryman)),
              onTap: () {})
        ])),
      ));
      for (final text in [
        'Prueba Repartidor',
        '🛵 El repartidor se dirige a recoger tu pedido'
      ]) {
        final style = tester
            .widget<RichText>(find.descendant(
                of: find.text(text), matching: find.byType(RichText)))
            .text
            .style;
        expect(style?.color, Colors.black87, reason: text);
      }
    });

    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('con repartidor y letra x$scale: sin desbordamiento',
          (tester) async {
        // Phone-like width: the header takes the width minus its margins.
        tester.view.physicalSize = const Size(720, 1568);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(
            FloatingHead(
                order: OrderModel.fromJson(_orderJson(
                    status: StatusOrder.assigned,
                    deliveryman: {
                      ..._deliveryman,
                      "fullName": "Prueba Repartidor Con Un Nombre Muy Largo"
                    })),
                onTap: () {}),
            textScale: scale));
        // A RenderFlex overflow would be reported here.
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Orden a cargo de'), findsOneWidget);
      });
    }

    testWidgets('tocar el icono sin repartidor centra el mapa', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(FloatingHead(
          order: OrderModel.fromJson(_orderJson()), onTap: () => taps++)));
      await tester.tap(find.byIcon(Icons.storefront_outlined));
      expect(taps, 1);
    });
  });
}
