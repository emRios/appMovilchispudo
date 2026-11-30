import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

import '../../constants/constants.dart';
import '../models/checkout_model.dart';

// Date and time of the card charge, in the local time of the phone.
String formatChargedAt(DateTime chargedAt) =>
    DateFormat('dd/MM/yyyy HH:mm:ss').format(chargedAt.toLocal());

// Lines of the receipt of a card charge (step 14, WI-031), all of them from
// the receipt that the server answers: the audit number of the sale (not the
// internal number of the payment trace), the affiliation and the terminal of
// the merchant, and only the last four digits of the card. The card holder
// is not printed: the PDF is saved on the phone.
List<MapEntry<String, String>> cardReceiptLines(CardReceipt receipt,
        {int? orderId}) =>
    [
      if (orderId != null) MapEntry('Pedido', '$orderId'),
      MapEntry('Fecha y hora', formatChargedAt(receipt.chargedAt)),
      MapEntry('Monto cobrado a la tarjeta',
          '$kCoin ${receipt.amount.toStringAsFixed(kCoinDecimals)}'),
      MapEntry('Tarjeta', 'XXXX-XXXX-XXXX-${receipt.cardLast4}'),
      MapEntry('Número de autorización', receipt.authorizationCode),
      MapEntry('Número de referencia', receipt.referenceNumber),
      MapEntry('Número de auditoría', receipt.traceNumber),
      MapEntry('Afiliación del comercio', receipt.affiliation),
      MapEntry('Terminal', receipt.terminal),
    ];

class PdfGenerator {
  // Receipt of a card charge of the new purchase, saved in the downloads of
  // the phone. Only the data of the server (cardReceiptLines).
  Future<File> generateCardReceiptPdf(CardReceipt receipt,
      {int? orderId}) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Pago con tarjeta NeoNet',
                style:
                    pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            for (final line in cardReceiptLines(receipt, orderId: orderId))
              pw.Text('${line.key}: ${line.value}',
                  style: const pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),
            pw.Text('¡Gracias por su compra!',
                style:
                    pw.TextStyle(fontSize: 16, fontStyle: pw.FontStyle.italic)),
          ],
        ),
      ),
    );

    // The downloads folder of the phone.
    Directory? directory;
    if (Platform.isIOS) {
      directory = await getDownloadsDirectory();
    } else {
      directory = Directory('/storage/emulated/0/Download');
      if (!directory.existsSync()) {
        directory = Directory("/storage/emulated/0/Downloads/");
      }
    }
    if (directory == null) {
      throw Exception("No se pudo obtener el directorio de descargas.");
    }
    final String name =
        'comprobante_chispudo_${receipt.traceNumber}_${DateFormat('yyyyMMddHHmm').format(receipt.chargedAt.toLocal())}.pdf';
    final file = File('${directory.path}/$name');
    return await file.writeAsBytes(await pdf.save());
  }
}
