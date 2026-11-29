import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/cart_summary_model.dart';

class DetailsProducts extends StatelessWidget {
  const DetailsProducts({
    Key? key,
    required this.cartSummary,
  }) : super(key: key);

  final CartSummaryModel cartSummary;

  @override
  Widget build(BuildContext context) {
    return DataTable(
      sortColumnIndex: 2,
      sortAscending: false,
      // Without space between columns the headers ran together
      // ("CantidadProducto").
      columnSpacing: kDefaultPadding,
      horizontalMargin: 20,
      columns: [
        DataColumn(label: Text(S.of(context).lNumber)),
        DataColumn(label: Text(S.of(context).lProduct)),
        DataColumn(label: Text(S.of(context).lTotal), numeric: true),
      ],
      rows: _dataRows(context),
    );
  }

  // The lines, the subtotal, the delivery fee and the total are the ones of
  // the server quote.
  List<DataRow> _dataRows(BuildContext context) {
    List<DataRow> rows = [];
    final quote = cartSummary.quote;
    if (quote == null) return rows;
    late String nota;
    for (var line in quote.products) {
      nota = line.note.isEmpty ? '' : ' (${line.note})';
      rows.add(_dataRowElement(
          c1: '${line.number}',
          c2: '${line.name} $nota',
          c3: line.total.toStringAsFixed(kCoinDecimals)));
    }

    rows.add(_dataRowElement(
        c1: S.of(context).lSubtotal,
        c3: quote.subtotal.toStringAsFixed(kCoinDecimals)));

    rows.add(_dataRowElement(
        c1: S.of(context).lDeliveryFee,
        c3: quote.deliveryFee.toStringAsFixed(kCoinDecimals)));

    rows.add(_dataRowElement(
        selected: true,
        c1: S.of(context).lTotal,
        c3: quote.total.toStringAsFixed(kCoinDecimals)));
    return rows;
  }

  DataRow _dataRowElement(
      {String c1 = '', String c2 = '', String c3 = '', bool selected = false}) {
    return DataRow(selected: selected, cells: [
      DataCell(Text(c1)),
      DataCell(Tooltip(
        message: c2,
        margin: const EdgeInsets.all(kDefaultPadding),
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Text(c2),
      )),
      DataCell(Text(c3))
    ]);
  }
}
