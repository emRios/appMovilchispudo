// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a es locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'es';

  static String m0(number) => "Mínimo de caracteres ${number}";

  static String m1(email) => "El correo ${email} ya está registrado";

  static String m2(minPurchaseAmountCard, coin) =>
      "El importe mínimo de compra con tarjeta de crédito es de ${minPurchaseAmountCard} ${coin}. Por favor, añada más productos a la cesta. O pague en efectivo";

  static String m3(name) => "El nombre ${name} ya está registrado";

  static String m4(phone) => "El celular ${phone} ya está registrado";

  static String m5(email) =>
      "El correo ${email} no figura en nuestros registros";

  static String m6(phone) => "Tu celular es: ${phone}";

  static String m7(labelCancelButton) =>
      "Si está seguro de querer cancelar el pedido, toque el botón (${labelCancelButton})";

  static String m8(amount, coin, phone) =>
      "La recarga de\n\n${amount} ${coin} al número\n\n${phone}\n\nse ha completado con éxito";

  static String m9(email) =>
      "Contraseña enviada a ${email}, si no vez el correo revisa en tu bandeja de SPAM";

  static String m10(alias) => "Cerca de ${alias}";

  static String m11(total) =>
      "El precio de tu pedido cambió: ahora es ${total}. ¿Quieres continuar?";

  static String m12(company) =>
      "Tu carrito tiene productos de ${company}. ¿Vaciarlo y añadir este?";

  static String m13(card, minimum) =>
      "Lo que queda para la tarjeta (${card}) es menor que ${minimum}. Paga en efectivo o apaga el crédito para pagar todo con tarjeta.";

  static String m14(orderId) =>
      "Tu pago anterior con tarjeta sí se completó: pedido ${orderId}. No se cobró de nuevo.";

  static String m15(code) =>
      "El banco rechazó la tarjeta (código ${code}). No se cobró nada. Puedes intentar con otra tarjeta o pagar en efectivo.";

  static String m16(orderId) =>
      "No sabemos si se cobró el pago del pedido ${orderId}. Un administrador lo revisará. No vuelvas a pagar este pedido.";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "tPaymentApproved":
            MessageLookupByLibrary.simpleMessage("Pago aprobado"),
        "lOrderNumber":
            MessageLookupByLibrary.simpleMessage("Pedido"),
        "lCard":
            MessageLookupByLibrary.simpleMessage("Tarjeta"),
        "lAuthorizationCode":
            MessageLookupByLibrary.simpleMessage("Número de autorización"),
        "lReferenceNumber":
            MessageLookupByLibrary.simpleMessage("Número de referencia"),
        "lAuditNumber":
            MessageLookupByLibrary.simpleMessage("Número de auditoría"),
        "lChargedAt":
            MessageLookupByLibrary.simpleMessage("Fecha y hora"),
        "lAffiliation":
            MessageLookupByLibrary.simpleMessage("Afiliación del comercio"),
        "lTerminal":
            MessageLookupByLibrary.simpleMessage("Terminal"),
        "bDownloadReceipt":
            MessageLookupByLibrary.simpleMessage("Descargar comprobante"),
        "mReceiptSaved":
            MessageLookupByLibrary.simpleMessage("El comprobante se guardó en Descargas."),
        "mReceiptNotSaved":
            MessageLookupByLibrary.simpleMessage("No se pudo guardar el comprobante."),
        "mChargingCard":
            MessageLookupByLibrary.simpleMessage("Procesando el pago con tarjeta. Puede tardar hasta 3 minutos; no cierres la app."),
        "mCheckingPreviousCardPayment":
            MessageLookupByLibrary.simpleMessage("Consultando cómo terminó tu pago anterior con tarjeta…"),
        "mPreviousCardPaymentDone": m14,
        "mPreviousCardPaymentUnknown":
            MessageLookupByLibrary.simpleMessage("Todavía no sabemos cómo terminó tu pago anterior con tarjeta. No se envió ningún pago nuevo; revisa tu conexión e inténtalo de nuevo."),
        "mCardPaymentNoAnswer":
            MessageLookupByLibrary.simpleMessage("No sabemos si se cobró tu tarjeta. No vuelvas a pagar: al pulsar «Pagar», la app consultará primero cómo terminó."),
        "mCardRejected":
            MessageLookupByLibrary.simpleMessage("El banco rechazó la tarjeta. No se cobró nada. Puedes intentar con otra tarjeta o pagar en efectivo."),
        "mCardRejectedWithCode": m15,
        "mCardNotCharged":
            MessageLookupByLibrary.simpleMessage("No se pudo cobrar la tarjeta y no se cobró nada. Puedes intentarlo de nuevo."),
        "tPaymentInDoubt":
            MessageLookupByLibrary.simpleMessage("No sabemos si se cobró tu pago"),
        "mPaymentInDoubt": m16,
        "mPaymentInDoubtNoOrder":
            MessageLookupByLibrary.simpleMessage("No sabemos si se cobró tu pago con tarjeta. Un administrador lo revisará. No vuelvas a pagar."),
        "mCheckoutNoAnswer":
            MessageLookupByLibrary.simpleMessage("No sabemos si tu pedido se creó. Revisa «Pedidos» antes de volver a pagar."),
        "mCreditNotEnough":
            MessageLookupByLibrary.simpleMessage("Tu crédito ya no alcanza para este pedido. Paga en efectivo o con tarjeta."),
        "tOrderCreated":
            MessageLookupByLibrary.simpleMessage("Tu pedido se creó"),
        "lPaidWithCredit":
            MessageLookupByLibrary.simpleMessage("Pagado con tu crédito"),
        "lPayCashOnDelivery":
            MessageLookupByLibrary.simpleMessage("Pagas en efectivo al repartidor"),
        "lChargedToCard":
            MessageLookupByLibrary.simpleMessage("Cobrado a tu tarjeta"),
        "lUseCredit":
            MessageLookupByLibrary.simpleMessage("Usar mi crédito"),
        "lCreditAvailable":
            MessageLookupByLibrary.simpleMessage("Disponible"),
        "lCreditNotWithCash":
            MessageLookupByLibrary.simpleMessage("El crédito no se usa al pagar en efectivo."),
        "lCreditToUse":
            MessageLookupByLibrary.simpleMessage("Crédito que se usará"),
        "lRemainingToPay":
            MessageLookupByLibrary.simpleMessage("Falta por pagar"),
        "lCashToDeliveryman":
            MessageLookupByLibrary.simpleMessage("En efectivo al repartidor"),
        "lWithCard":
            MessageLookupByLibrary.simpleMessage("Con tarjeta"),
        "mCardBelowMinimum": m13,
        "bAccept": MessageLookupByLibrary.simpleMessage("Aceptar"),
        "bCancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
        "bChangePassword":
            MessageLookupByLibrary.simpleMessage("Cambiar contraseña"),
        "bConfirm": MessageLookupByLibrary.simpleMessage("Confirmar"),
        "bContinue": MessageLookupByLibrary.simpleMessage("Continuar"),
        "bDone": MessageLookupByLibrary.simpleMessage("Hecho"),
        "bEstablishLocation":
            MessageLookupByLibrary.simpleMessage("Establecer ubicación"),
        "bFinish": MessageLookupByLibrary.simpleMessage("Finalizar"),
        "bLogin": MessageLookupByLibrary.simpleMessage("Ingresar"),
        "bNewAddress":
            MessageLookupByLibrary.simpleMessage("Añadir una nueva dirección"),
        "bNewProduct": MessageLookupByLibrary.simpleMessage("Nuevo producto"),
        "bOffline": MessageLookupByLibrary.simpleMessage("Fuera de línea"),
        "bOnline": MessageLookupByLibrary.simpleMessage("En línea"),
        "bPay": MessageLookupByLibrary.simpleMessage("Pagar"),
        "bQualify": MessageLookupByLibrary.simpleMessage("Calificar"),
        "bRecoverAccount":
            MessageLookupByLibrary.simpleMessage("Recuperar cuenta"),
        "bReturn": MessageLookupByLibrary.simpleMessage("Regresar"),
        "bRouteClient": MessageLookupByLibrary.simpleMessage("Ruta al cliente"),
        "bRouteStore": MessageLookupByLibrary.simpleMessage("Ruta a la tienda"),
        "bSaveChanges": MessageLookupByLibrary.simpleMessage("Guardar"),
        "bSelectAddress":
            MessageLookupByLibrary.simpleMessage("Seleccione una dirección"),
        "bSelectPhoto":
            MessageLookupByLibrary.simpleMessage("Seleccione una foto"),
        "bSignin": MessageLookupByLibrary.simpleMessage("Acceder"),
        "bSignup": MessageLookupByLibrary.simpleMessage("Registrarse"),
        "bUpload": MessageLookupByLibrary.simpleMessage("Subir"),
        "eValidatoAmount":
            MessageLookupByLibrary.simpleMessage("Monto Incorrecto"),
        "eValidatoCharacters": m0,
        "eValidatoEmail": MessageLookupByLibrary.simpleMessage(
            "El formato del correo es incorrecto"),
        "eValidatoPhone": MessageLookupByLibrary.simpleMessage(
            "El formato del celular es incorrecto"),
        "emptyTab2": MessageLookupByLibrary.simpleMessage(
            " No tienes pedidos pendientes"),
        "errDeleteAllAddress": MessageLookupByLibrary.simpleMessage(
            "No puedes eliminar todas las direcciones. Debes tener al menos una"),
        "errDeliverymanNotFound": MessageLookupByLibrary.simpleMessage(
            "El número que proporciono no pertenece a ningún repartidor registrado"),
        "errEmailUnique": m1,
        "errManagerCannotBeDeliveryman": MessageLookupByLibrary.simpleMessage(
            "El número de teléfono que proporciono está asignado a una tienda (rol manager) por lo que no puede ser repartidor (rol deliveryman)"),
        "errMinPurchaseAmountCard": m2,
        "errNameUnique": m3,
        "errNoStoresAvailable": MessageLookupByLibrary.simpleMessage(
            "La tienda de tu pedido está cerrada en este momento; podrás pagar cuando abra."),
        "errPhoneNumber": MessageLookupByLibrary.simpleMessage(
            "Por favor agrega un número de teléfono"),
        "errPhoneNumberAgain": MessageLookupByLibrary.simpleMessage(
            "Por favor agrega de nuevo el número de teléfono"),
        "errPhoneUnique": m4,
        "errPleaseUploadImage":
            MessageLookupByLibrary.simpleMessage("Por favor, sube una imagen"),
        "errRecoverAccount": m5,
        "errStoreClosedOrder": MessageLookupByLibrary.simpleMessage(
            "La tienda cerró y no se pudo crear tu pedido. Tu carrito sigue guardado."),
        "errUnknown": MessageLookupByLibrary.simpleMessage(
            "Oops, algo parece haber ido mal, por favor, inténtelo de nuevo más tarde"),
        "errdeliverymanCannotBeManager": MessageLookupByLibrary.simpleMessage(
            "El número de teléfono que proporciono está asignado a un repartidor (rol deliveryman) por lo que no puede ser tienda (rol manager)"),
        "hAddress": MessageLookupByLibrary.simpleMessage("Dirección"),
        "hAlias": MessageLookupByLibrary.simpleMessage("Alias"),
        "hChat": MessageLookupByLibrary.simpleMessage("Escribe tu mensaje"),
        "hEmail": MessageLookupByLibrary.simpleMessage("Correo"),
        "hFullName": MessageLookupByLibrary.simpleMessage("Nombre completo"),
        "hNoteProdcut":
            MessageLookupByLibrary.simpleMessage("Nota para el producto"),
        "hPassword": MessageLookupByLibrary.simpleMessage("Contraseña"),
        "hPhone": MessageLookupByLibrary.simpleMessage("Celular"),
        "hProductDescription":
            MessageLookupByLibrary.simpleMessage("Descripción del producto"),
        "hProductName":
            MessageLookupByLibrary.simpleMessage("Nombre del producto"),
        "hYourPhoneNumber": m6,
        "lAddedCart":
            MessageLookupByLibrary.simpleMessage("Agregado al carrito"),
        "lAmount": MessageLookupByLibrary.simpleMessage("Monto"),
        "lClient": MessageLookupByLibrary.simpleMessage("Cliente"),
        "lClosed": MessageLookupByLibrary.simpleMessage("Cerrado"),
        "lDeliveryAddress":
            MessageLookupByLibrary.simpleMessage("Dirección de entrega"),
        "lDeliveryFee": MessageLookupByLibrary.simpleMessage("Envío"),
        "lDeliveryman": MessageLookupByLibrary.simpleMessage("Repartidor"),
        "lFriday": MessageLookupByLibrary.simpleMessage("Viernes"),
        "lHAmounValid": MessageLookupByLibrary.simpleMessage(
            "Importe a reembolsar por tarjeta de crédito"),
        "lHBalanceValid": MessageLookupByLibrary.simpleMessage(
            "Balance para poder tomar pedidos"),
        "lHMoneyValid": MessageLookupByLibrary.simpleMessage(
            "Este importe reduce automáticamente el pago"),
        "lMonday": MessageLookupByLibrary.simpleMessage("Lunes"),
        "lNewAddress": MessageLookupByLibrary.simpleMessage("Nueva dirección"),
        "lNumber": MessageLookupByLibrary.simpleMessage("Cantidad"),
        "lOrderBy": MessageLookupByLibrary.simpleMessage("Orden a cargo de"),
        "lPayCash": MessageLookupByLibrary.simpleMessage("Pagar en efectivo"),
        "lPayMoney": MessageLookupByLibrary.simpleMessage("Pagar con tarjeta"),
        "lPaymentMethods":
            MessageLookupByLibrary.simpleMessage("Métodos de pago"),
        "lPrice": MessageLookupByLibrary.simpleMessage("Precio"),
        "lProduct": MessageLookupByLibrary.simpleMessage("Producto"),
        "lSaturday": MessageLookupByLibrary.simpleMessage("Sábado"),
        "lSearch": MessageLookupByLibrary.simpleMessage("Buscar"),
        "lSelect": MessageLookupByLibrary.simpleMessage("Seleccionar"),
        "lStatusOrderAssigned": MessageLookupByLibrary.simpleMessage(
            "🛵 El repartidor se dirige a recoger tu pedido"),
        "lStatusOrderCancelled": MessageLookupByLibrary.simpleMessage(
            "🥺 Oops. Lo sentimos, pero el pedido ha sido cancelado. Por favor, califiqua tu experiencia"),
        "lStatusOrderDelivered": MessageLookupByLibrary.simpleMessage(
            "🥳 Gracias por preferirnos. Por favor, califiqua tu experiencia"),
        "lStatusOrderQualified":
            MessageLookupByLibrary.simpleMessage("Gracias por preferirnos"),
        "lStatusOrderReturned":
            MessageLookupByLibrary.simpleMessage("🔎 Buscando otro repartidor"),
        "lStatusOrderStarted": MessageLookupByLibrary.simpleMessage(
            "👨🏼‍🍳 El restaurante está preparando tu pedido"),
        "lStatusOrderTaken": MessageLookupByLibrary.simpleMessage(
            "💚 El repartidor ya tiene tu pedido"),
        "lSunday": MessageLookupByLibrary.simpleMessage("Domingo"),
        "lTMoneyValid": MessageLookupByLibrary.simpleMessage(
            "Money. Válido sólo con tarjeta de crédito"),
        "lThursday": MessageLookupByLibrary.simpleMessage("Jueves"),
        "lTotal": MessageLookupByLibrary.simpleMessage("Total"),
        "lTuesday": MessageLookupByLibrary.simpleMessage("Martes"),
        "lWednesday": MessageLookupByLibrary.simpleMessage("Miércoles"),
        "lselectCategory":
            MessageLookupByLibrary.simpleMessage("Selecciona una categoría"),
        "lselectPayment": MessageLookupByLibrary.simpleMessage(
            "Selecciona un método de pago"),
        "mChargeNotVoided": MessageLookupByLibrary.simpleMessage(
            "No se pudo anular el cobro; el importe quedó en tu saldo."),
        "mChargeVoided": MessageLookupByLibrary.simpleMessage(
            "Se anuló el cobro de tu tarjeta."),
        "mDCancelOrder": m7,
        "mDConfirmOrder": MessageLookupByLibrary.simpleMessage(
            "Confirma que has recogido el pedido"),
        "mDFinish": MessageLookupByLibrary.simpleMessage(
            "Por favor califica al cliente"),
        "mDLogoutSession": MessageLookupByLibrary.simpleMessage(
            "Seguro que quieres cerrar la sesión?"),
        "mDStoreClosed": MessageLookupByLibrary.simpleMessage(
            "Esta tienda está cerrada, puedes ver sus productos pero no podrás hacer una compra hasta que la tienda esté abierta"),
        "mEither": MessageLookupByLibrary.simpleMessage("o bien"),
        "mIncorrectLogin": MessageLookupByLibrary.simpleMessage(
            "Usuario o contraseña incorrectos"),
        "mNothingToPay": MessageLookupByLibrary.simpleMessage(
            "No hay productos que pagar en este pedido."),
        "lSubtotal": MessageLookupByLibrary.simpleMessage("Subtotal"),
        "mPriceChanged": m11,
        "mProductsUnavailable": MessageLookupByLibrary.simpleMessage(
            "Algunos productos ya no están disponibles y se quitaron de tu carrito."),
        "mChargeInBalance": MessageLookupByLibrary.simpleMessage(
            "El cobro de tu tarjeta quedó en tu saldo."),
        "mOtherCompanyInCart": m12,
        "bEmptyAndAdd": MessageLookupByLibrary.simpleMessage("Vaciar y añadir"),
        "mSeveralCompanies": MessageLookupByLibrary.simpleMessage(
            "Tu carrito tiene productos de varias empresas. Deja solo los de una para pagar."),
        "mPartialAmountInBalance": MessageLookupByLibrary.simpleMessage(
            "El importe del pedido no creado quedó en tu saldo."),
        "mRAddressRemoved":
            MessageLookupByLibrary.simpleMessage("Dirección eliminada"),
        "mRChangesMadeCorrectly": MessageLookupByLibrary.simpleMessage(
            "Cambios realizados correctamente"),
        "mRConfirmOrde": MessageLookupByLibrary.simpleMessage(
            "En hora buena. Notificamos que has recogido el pedido"),
        "mRStoreCongratulations": MessageLookupByLibrary.simpleMessage(
            "Felicitaciones, has registrado correctamente tu tienda. Ahora crea tus productos y empieza a vender"),
        "mRTopUpBalance": m8,
        "mRecoverAccount": m9,
        "mRinsufficientBalance": MessageLookupByLibrary.simpleMessage(
            "Fondos insuficientes. Por favor, recarga tu saldo"),
        "mRorderFulfilled": MessageLookupByLibrary.simpleMessage(
            "Oops, la solicitud ya se ha atendido"),
        "mSomeStoresClosed": MessageLookupByLibrary.simpleMessage(
            "Algunas tiendas de tu carrito están cerradas; sus productos no se incluyen en este pago."),
        "mStoreClosedNoCharge": MessageLookupByLibrary.simpleMessage(
            "La tienda está cerrada; no se hizo ningún cobro."),
        "sFeatured":
            MessageLookupByLibrary.simpleMessage("Las personas los aman"),
        "sSlideApply":
            MessageLookupByLibrary.simpleMessage("Desliza para aplicar"),
        "sTCategory":
            MessageLookupByLibrary.simpleMessage("Filtrar por categoria"),
        "sTCompanyPopular":
            MessageLookupByLibrary.simpleMessage("No te los puedes perder"),
        "sTCompanyTop":
            MessageLookupByLibrary.simpleMessage("Tienes que probarlos"),
        "sTOrders": MessageLookupByLibrary.simpleMessage("En camnino"),
        "tAbout": MessageLookupByLibrary.simpleMessage("Acerca de"),
        "tAddress": MessageLookupByLibrary.simpleMessage("Direccion"),
        "tAddresses": MessageLookupByLibrary.simpleMessage("Direcciones"),
        "tAppBarOrders": MessageLookupByLibrary.simpleMessage("Pedidos"),
        "tCartSummary": MessageLookupByLibrary.simpleMessage(
            "Resumen y dirección de entrega"),
        "tCategories": MessageLookupByLibrary.simpleMessage("Categorias"),
        "tCloseTo": m10,
        "tClosingTime": MessageLookupByLibrary.simpleMessage("HORA DE CIERRE"),
        "tCompanyPopular":
            MessageLookupByLibrary.simpleMessage("Lo más comprado"),
        "tCompanyTop":
            MessageLookupByLibrary.simpleMessage("Los mejor valorados"),
        "tFeatured": MessageLookupByLibrary.simpleMessage("Destacados"),
        "tMyOrder": MessageLookupByLibrary.simpleMessage("Mi pedido"),
        "tNotifications":
            MessageLookupByLibrary.simpleMessage("Notificaciones"),
        "tOpeningTime":
            MessageLookupByLibrary.simpleMessage("HORA DE APERTURA"),
        "tOrders": MessageLookupByLibrary.simpleMessage("🛵"),
        "tPetitions": MessageLookupByLibrary.simpleMessage("Pedidos"),
        "tPetitionsHistory": MessageLookupByLibrary.simpleMessage("Historial"),
        "tRegisterStore":
            MessageLookupByLibrary.simpleMessage("Registra tu tienda"),
        "tRequests": MessageLookupByLibrary.simpleMessage("Pedidos"),
        "tRequestsHistory": MessageLookupByLibrary.simpleMessage("Historial"),
        "tStore": MessageLookupByLibrary.simpleMessage("Productos"),
        "tStores": MessageLookupByLibrary.simpleMessage("Mis tiendas"),
        "tTStore": MessageLookupByLibrary.simpleMessage("Solo para ti"),
        "tTopUpBalance":
            MessageLookupByLibrary.simpleMessage("Recarga de saldo"),
        "tWelcome": MessageLookupByLibrary.simpleMessage(
            "Dinos de que lugar te mostramos los mejores restaurantes"),
        "tab1": MessageLookupByLibrary.simpleMessage("Tiendas"),
        "tab2": MessageLookupByLibrary.simpleMessage("En camino")
      };
}
