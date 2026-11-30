import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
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

    // The same folder as the receipt of the old flow.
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

  Future<File> generateReceiptPdf({
    required String paymentMethod, // Método de Pago (NeoNet)
    //required String transactionDateTime, // Fecha y hora de la transacción
    required double amount, // Monto de la venta
    required String cardHolderName, // Nombre del Tarjetahabiente
    required String cardNumber, //enmascarada (ejemplo: XXXX-XXXX-XXXX0416)
    required String retrievalRefNo, // Número de Referencia
    required String authIdResponse, // Número de Autorización
    required String merchantAffiliation, // Afiliación del Comercio
    required int systemsTraceNo, // Número de Auditoría
  }) async {
    final pdf = pw.Document();

    String maskedCardNumber = maskCardNumber(cardNumber);
    String transactionDateTime = DateTime.now().toString();
    bool dirDownloadExists = true;

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Pago NeoNet',
                    style: pw.TextStyle(
                        fontSize: 30, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                pw.Text('Método de Pago: $paymentMethod',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.Text('Fecha y hora: $transactionDateTime',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 20),
                //pw.Text('Monto de la Venta: \$${amount.toStringAsFixed(2)}',
                pw.Text(
                    'Monto de la Venta: $kCoin ${amount.toStringAsFixed(2)}',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.Text('Nombre del Tarjetahabiente: $cardHolderName',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.Text('Número de Tarjeta: $maskedCardNumber',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 20),
                pw.Text('Número de Referencia: $retrievalRefNo',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.Text('Número de Autorización: $authIdResponse',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.Text('Afiliación del Comercio: $merchantAffiliation',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.Text('Número de Auditoría: $systemsTraceNo',
                    style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 20),
                pw.Text('¡Gracias por su compra!',
                    style: pw.TextStyle(
                        fontSize: 16, fontStyle: pw.FontStyle.italic)),
              ],
            ),
          ); // Center
        },
      ),
    );

    Directory? directory;

    if (Platform.isIOS) {
      directory = await getDownloadsDirectory();
    } else {
      directory = Directory('/storage/emulated/0/Download');

      dirDownloadExists = directory.existsSync();
      if (!dirDownloadExists) {
        directory = Directory("/storage/emulated/0/Downloads/");
      }
    }

    // Asegúrate de que directory no es nulo
    if (directory == null) {
      throw Exception("No se pudo obtener el directorio de descargas.");
    }
    // Guardar el PDF en la carpeta de descargas del dispositivo
    // final outputDir = await getDownloadsDirectory();
    final String formattedDate =
        DateFormat('yyyyMMddHHmm').format(DateTime.now());
    final outputPath = "${directory.path}/compra_chispudo_$formattedDate.pdf";
    final file = File(outputPath);

    return await file.writeAsBytes(await pdf.save());
  }

  String maskCardNumber(String cardNumber) {
    if (cardNumber.length < 16) {
      throw Exception('El número de tarjeta debe tener al menos 16 dígitos.');
    }
    // Enmascarar el número de tarjeta
    return 'XXXX-XXXX-XXXX-${cardNumber.substring(cardNumber.length - 4)}';
  }

// Método para preguntar al usuario si desea descargar el PDF
  Future<void> askToDownloadPdf(
      String paymentMethod, // Método de Pago (NeoNet)
      double amount, // Monto de la venta
      String cardHolderName, // Nombre del Tarjetahabiente
      String cardNumber, //enmascarada (ejemplo: XXXX-XXXX-XXXX0416)
      String retrievalRefNo, // Número de Referencia
      String authIdResponse, // Número de Autorización
      String merchantAffiliation, // Afiliación del Comercio
      int systemsTraceNo, // Número de Auditoría
      BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Descargar PDF"),
          content: const Text("¿Deseas descargar el recibo en PDF?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await generateReceiptPdf(
                  paymentMethod: paymentMethod,
                  amount: amount,
                  cardHolderName: cardHolderName,
                  cardNumber: cardNumber,
                  retrievalRefNo: retrievalRefNo,
                  authIdResponse: authIdResponse,
                  merchantAffiliation: merchantAffiliation,
                  systemsTraceNo: systemsTraceNo,
                );
                // No olvides capturar errores y manejar la UI después de la descarga.
              },
              child: const Text("Descargar"),
            ),
          ],
        );
      },
    );
  }
}
