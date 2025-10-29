import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_credit_card/credit_card_brand.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:planck/src/common//credit_card_validator.dart'; // Ajusta el path según tu estructura de archivos
//import 'package:planck/src/widgets/credit_card/credit_card_model.dart';

class CreditCard extends StatefulWidget {
  //final Completer<bool> completer;
  final Completer<CreditCardModel?> completer;

  const CreditCard({super.key, required this.completer});

  // const CreditCard({super.key, required Completer<bool> completer});

  @override
  State<StatefulWidget> createState() {
    return CreditCardView();
  }
}

class CreditCardView extends State<CreditCard> {
  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  bool isCvvFocused = false;
  OutlineInputBorder? border;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void initState() {
    border = const OutlineInputBorder(
      borderSide: BorderSide(
        color: Colors.black,
      ),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Credit Card Payment'),
        leading: IconButton(
          icon: const Icon(Icons.close), // Icono de cerrar
          onPressed: () {
            if (!widget.completer.isCompleted) {
              widget.completer
                  .complete(null); // Indica que la validación no fue exitosa
            }
            Navigator.pop(
                context); // Cierra la pantalla y regresa a _onPressedBuy
            // Navigator.pop(
            //     context); // Cierra la pantalla y regresa a _onPressedBuy
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const SizedBox(
              height: 30,
            ),
            CreditCardWidget(
              cardNumber: cardNumber,
              expiryDate: expiryDate,
              cardHolderName: cardHolderName,
              cvvCode: cvvCode,
              //bankName: 'Axis Bank',
              showBackView: false,
              animationDuration: Duration.zero,
              obscureCardNumber: true,
              obscureCardCvv: true,
              labelCardHolder: 'NOMBRE DE LA TARJETA',
              isHolderNameVisible: true,
              cardBgColor: Colors.blueGrey.shade700,
              isSwipeGestureEnabled: true,
              onCreditCardWidgetChange: (CreditCardBrand creditCardBrand) {},
              customCardTypeIcons: <CustomCardTypeIcon>[
                CustomCardTypeIcon(
                  cardType: CardType.mastercard,
                  cardImage: Image.asset(
                    'assets/mastercard.png',
                    height: 48,
                    width: 48,
                  ),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    CreditCardForm(
                      formKey: formKey,
                      obscureCvv: true,
                      obscureNumber: true,
                      cardNumber: cardNumber,
                      cvvCode: cvvCode,
                      isHolderNameVisible: true,
                      isCardNumberVisible: true,
                      isExpiryDateVisible: true,
                      cardHolderName: cardHolderName,
                      expiryDate: expiryDate,
                      themeColor: Colors.blue,
                      textColor: Colors.black,
                      cardNumberDecoration: InputDecoration(
                          labelText: 'Número',
                          hintText: 'XXXX XXXX XXXX XXXX',
                          hintStyle: const TextStyle(color: Colors.black),
                          labelStyle: const TextStyle(color: Colors.black),
                          focusedBorder: border,
                          enabledBorder: border,
                          errorBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.red,
                            ),
                          )),
                      expiryDateDecoration: InputDecoration(
                        hintStyle: const TextStyle(color: Colors.black),
                        labelStyle: const TextStyle(color: Colors.black),
                        focusedBorder: border,
                        enabledBorder: border,
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.red,
                          ),
                        ),
                        labelText: 'Vigencia',
                        hintText: 'XX/XX',
                      ),
                      cvvCodeDecoration: InputDecoration(
                        hintStyle: const TextStyle(color: Colors.black),
                        labelStyle: const TextStyle(color: Colors.black),
                        focusedBorder: border,
                        enabledBorder: border,
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.red,
                          ),
                        ),
                        labelText: 'CVV',
                        hintText: 'XXX',
                      ),
                      cardHolderDecoration: InputDecoration(
                        hintStyle: const TextStyle(color: Colors.black),
                        labelStyle: const TextStyle(color: Colors.black),
                        focusedBorder: border,
                        enabledBorder: border,
                        labelText: 'Nombre',
                      ),
                      onCreditCardModelChange: onCreditCardModel,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    GestureDetector(
                      onTap: () {
                        try {
                          if (formKey.currentState!.validate()) {
                            String? cardNumberValidation = CreditCardValidator
                                .validateCardNumWithLuhnAlgorithm(cardNumber);

                            String? expiryDateValidation =
                                CreditCardValidator.validateExpiryDate(
                                    expiryDate);

                            if (cardNumberValidation == null &&
                                expiryDateValidation == null) {
                              // Si ambas validaciones son exitosas
                              if (!widget.completer.isCompleted) {
                                widget.completer.complete(
                                  CreditCardModel(
                                    cardNumber: cardNumber,
                                    expiryDate: expiryDate,
                                    cardHolderName: cardHolderName,
                                    cvvCode: cvvCode,
                                    isCvvFocused: isCvvFocused,
                                  ),
                                ); // Indica que la validación fue exitosa
                              }
                              Navigator.of(context).pop();
                            } else {
                              String errorMessage =
                                  cardNumberValidation ?? expiryDateValidation!;
                              _showInvalidDialog(context, errorMessage);

                              if (!widget.completer.isCompleted) {
                                widget.completer.complete(
                                    null); // Indica que la validación no fue exitosa
                              }
                            }
                          } else {
                            _showInvalidDialog(context, 'invalid!');
                            if (!widget.completer.isCompleted) {
                              widget.completer.complete(
                                  null); // Indica que la validación no fue exitosa
                            }
                          }
                        } catch (e) {
                          // Si ocurre algún error inesperado, manejarlo aquí
                          if (!widget.completer.isCompleted) {
                            widget.completer.completeError(
                                e); // Completa el futuro con un error
                          }
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: const Text(
                          'Validate',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'halter',
                            fontSize: 14,
                            package: 'flutter_credit_card',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _showValidDialog(
    BuildContext context,
  ) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "Valid",
          ),
          content: const Text("Your card successfully valid !!!"),
          actions: [
            TextButton(
                child: const Text(
                  "Ok",
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                }),
          ],
        );
      },
    );
  }

  _showInvalidDialog(
    BuildContext context,
    String errorMessage, // Añadir un mensaje de error personalizado
  ) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "Invalid",
            style: TextStyle(
                color: Colors.red), // Puedes usar otro color si prefieres
          ),
          content: Text(errorMessage), // Mostrar el mensaje de error
          actions: [
            TextButton(
                child: const Text(
                  "Ok",
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                }),
          ],
        );
      },
    );
  }

  // void onCreditCardModel(CreditCardModel? creditCardModel) {
  //   setState(() {
  //     cardNumber = creditCardModel!.cardNumber;
  //     expiryDate = creditCardModel.expiryDate;
  //     cardHolderName = creditCardModel.cardHolderName;
  //     cvvCode = creditCardModel.cvvCode;
  //     isCvvFocused = creditCardModel.isCvvFocused;
  //   });
  // }

  void onCreditCardModel(dynamic creditCardModel) {
    if (creditCardModel is CreditCardModel) {
      setState(() {
        cardNumber = creditCardModel.cardNumber;
        expiryDate = creditCardModel.expiryDate;
        cardHolderName = creditCardModel.cardHolderName;
        cvvCode = creditCardModel.cvvCode;
        isCvvFocused = creditCardModel.isCvvFocused;
      });
    }
  }
}
