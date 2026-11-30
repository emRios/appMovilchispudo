// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(number) => "Minimum of characters ${number}";

  static String m1(email) => "The email ${email} is already registered";

  static String m2(minPurchaseAmountCard, coin) =>
      "The minimum credit card purchase amount is ${minPurchaseAmountCard} ${coin}. Please add more products to the cart. Or pay cash";

  static String m3(name) => "The name ${name} is already registered";

  static String m4(phone) => "The phone number ${phone} is already registered";

  static String m5(email) =>
      "The email address ${email} is not in our records.";

  static String m6(phone) => "Your phone number is: ${phone}";

  static String m7(labelCancelButton) =>
      "If you are sure you want to cancel the order, touch on the (${labelCancelButton}) button";

  static String m8(amount, coin, phone) =>
      "The recharge of\n\n${amount} ${coin} to the number\n\n${phone}\n\nhas been successfully completed";

  static String m9(email) =>
      "Password sent to ${email}, if you don\'t see the email check your SPAM folder";

  static String m10(alias) => "Close to ${alias}";

  static String m11(total) =>
      "The price of your order changed: it is now ${total}. Do you want to continue?";

  static String m12(company) =>
      "Your cart has products from ${company}. Empty it and add this one?";

  static String m13(card, minimum) =>
      "What is left for the card (${card}) is below ${minimum}. Pay in cash or switch off the credit to pay everything by card.";

  static String m14(orderId) =>
      "Your previous card payment did go through: order ${orderId}. Nothing was charged again.";

  static String m15(code) =>
      "The bank rejected the card (code ${code}). Nothing was charged. You can try another card or pay in cash.";

  static String m16(orderId) =>
      "We do not know whether the payment of order ${orderId} was charged. An administrator will review it. Do not pay this order again.";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "tPaymentApproved":
            MessageLookupByLibrary.simpleMessage("Payment approved"),
        "lOrderNumber":
            MessageLookupByLibrary.simpleMessage("Order"),
        "lCard":
            MessageLookupByLibrary.simpleMessage("Card"),
        "lAuthorizationCode":
            MessageLookupByLibrary.simpleMessage("Authorization number"),
        "lReferenceNumber":
            MessageLookupByLibrary.simpleMessage("Reference number"),
        "lAuditNumber":
            MessageLookupByLibrary.simpleMessage("Audit number"),
        "lChargedAt":
            MessageLookupByLibrary.simpleMessage("Date and time"),
        "lAffiliation":
            MessageLookupByLibrary.simpleMessage("Merchant affiliation"),
        "lTerminal":
            MessageLookupByLibrary.simpleMessage("Terminal"),
        "bDownloadReceipt":
            MessageLookupByLibrary.simpleMessage("Download receipt"),
        "mReceiptSaved":
            MessageLookupByLibrary.simpleMessage("The receipt was saved in Downloads."),
        "mReceiptNotSaved":
            MessageLookupByLibrary.simpleMessage("The receipt could not be saved."),
        "mChargingCard":
            MessageLookupByLibrary.simpleMessage("Processing the card payment. It can take up to 3 minutes; do not close the app."),
        "mCheckingPreviousCardPayment":
            MessageLookupByLibrary.simpleMessage("Checking how your previous card payment ended…"),
        "mPreviousCardPaymentDone": m14,
        "mPreviousCardPaymentUnknown":
            MessageLookupByLibrary.simpleMessage("We do not know yet how your previous card payment ended. No new payment was sent; check your connection and try again."),
        "mCardPaymentNoAnswer":
            MessageLookupByLibrary.simpleMessage("We do not know whether your card was charged. Do not pay again: when you press \"Pay\", the app will first check how it ended."),
        "mCardRejected":
            MessageLookupByLibrary.simpleMessage("The bank rejected the card. Nothing was charged. You can try another card or pay in cash."),
        "mCardRejectedWithCode": m15,
        "mCardNotCharged":
            MessageLookupByLibrary.simpleMessage("The card could not be charged and nothing was charged. You can try again."),
        "tPaymentInDoubt":
            MessageLookupByLibrary.simpleMessage("We do not know whether your payment went through"),
        "mPaymentInDoubt": m16,
        "mPaymentInDoubtNoOrder":
            MessageLookupByLibrary.simpleMessage("We do not know whether your card payment was charged. An administrator will review it. Do not pay again."),
        "mCheckoutNoAnswer":
            MessageLookupByLibrary.simpleMessage("We do not know whether your order was created. Check \"Orders\" before paying again."),
        "mCreditNotEnough":
            MessageLookupByLibrary.simpleMessage("Your credit no longer covers this order. Pay in cash or by card."),
        "tOrderCreated":
            MessageLookupByLibrary.simpleMessage("Your order was created"),
        "lPaidWithCredit":
            MessageLookupByLibrary.simpleMessage("Paid with your credit"),
        "lPayCashOnDelivery":
            MessageLookupByLibrary.simpleMessage("You pay the delivery person in cash"),
        "lChargedToCard":
            MessageLookupByLibrary.simpleMessage("Charged to your card"),
        "lUseCredit":
            MessageLookupByLibrary.simpleMessage("Use my credit"),
        "lCreditAvailable":
            MessageLookupByLibrary.simpleMessage("Available"),
        "lCreditNotWithCash":
            MessageLookupByLibrary.simpleMessage("Credit is not used when paying in cash."),
        "lCreditToUse":
            MessageLookupByLibrary.simpleMessage("Credit to be used"),
        "lRemainingToPay":
            MessageLookupByLibrary.simpleMessage("Left to pay"),
        "lCashToDeliveryman":
            MessageLookupByLibrary.simpleMessage("In cash to the delivery person"),
        "lWithCard":
            MessageLookupByLibrary.simpleMessage("By card"),
        "mCardBelowMinimum": m13,
        "bAccept": MessageLookupByLibrary.simpleMessage("Accept"),
        "bCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
        "bChangePassword":
            MessageLookupByLibrary.simpleMessage("Change password"),
        "bConfirm": MessageLookupByLibrary.simpleMessage("Confirm"),
        "bContinue": MessageLookupByLibrary.simpleMessage("Continue"),
        "bDone": MessageLookupByLibrary.simpleMessage("Done"),
        "bEstablishLocation":
            MessageLookupByLibrary.simpleMessage("Set location"),
        "bFinish": MessageLookupByLibrary.simpleMessage("Finish"),
        "bLogin": MessageLookupByLibrary.simpleMessage("Login"),
        "bNewAddress":
            MessageLookupByLibrary.simpleMessage("Add a new address"),
        "bNewProduct": MessageLookupByLibrary.simpleMessage("New product"),
        "bOffline": MessageLookupByLibrary.simpleMessage("Offline"),
        "bOnline": MessageLookupByLibrary.simpleMessage("Online"),
        "bPay": MessageLookupByLibrary.simpleMessage("Pay"),
        "bQualify": MessageLookupByLibrary.simpleMessage("Qualify"),
        "bRecoverAccount":
            MessageLookupByLibrary.simpleMessage("Recover account"),
        "bReturn": MessageLookupByLibrary.simpleMessage("Return"),
        "bRouteClient":
            MessageLookupByLibrary.simpleMessage("Route to the client"),
        "bRouteStore":
            MessageLookupByLibrary.simpleMessage("Route to the store"),
        "bSaveChanges": MessageLookupByLibrary.simpleMessage("Save"),
        "bSelectAddress":
            MessageLookupByLibrary.simpleMessage("Select an address"),
        "bSelectPhoto": MessageLookupByLibrary.simpleMessage("Select a photo"),
        "bSignin": MessageLookupByLibrary.simpleMessage("Sign in"),
        "bSignup": MessageLookupByLibrary.simpleMessage("Sign up"),
        "bUpload": MessageLookupByLibrary.simpleMessage("Upload"),
        "eValidatoAmount":
            MessageLookupByLibrary.simpleMessage("Incorrect Amount"),
        "eValidatoCharacters": m0,
        "eValidatoEmail": MessageLookupByLibrary.simpleMessage(
            "The mail format is incorrect"),
        "eValidatoPhone": MessageLookupByLibrary.simpleMessage(
            "The phone number format is incorrect"),
        "emptyTab2": MessageLookupByLibrary.simpleMessage(
            "You have does not pending orders"),
        "errDeleteAllAddress": MessageLookupByLibrary.simpleMessage(
            "You cannot delete all addresses. You must have at least one"),
        "errDeliverymanNotFound": MessageLookupByLibrary.simpleMessage(
            "The number I provide does not belong to any registered deliveryman"),
        "errEmailUnique": m1,
        "errManagerCannotBeDeliveryman": MessageLookupByLibrary.simpleMessage(
            "The phone number I provide is assigned to a store (manager role) so it cannot deliveryman (deliveryman role)"),
        "errMinPurchaseAmountCard": m2,
        "errNameUnique": m3,
        "errNoStoresAvailable": MessageLookupByLibrary.simpleMessage(
            "The store for your order is closed right now; you can pay once it opens."),
        "errPhoneNumber":
            MessageLookupByLibrary.simpleMessage("Please add a phone number"),
        "errPhoneNumberAgain": MessageLookupByLibrary.simpleMessage(
            "Please add the phone number again"),
        "errPhoneUnique": m4,
        "errPleaseUploadImage":
            MessageLookupByLibrary.simpleMessage("Please upload an image"),
        "errRecoverAccount": m5,
        "errStoreClosedOrder": MessageLookupByLibrary.simpleMessage(
            "The store closed and your order could not be placed. Your cart is still saved."),
        "errUnknown": MessageLookupByLibrary.simpleMessage(
            "Oops, something seems to have gone wrong, please try again later"),
        "errdeliverymanCannotBeManager": MessageLookupByLibrary.simpleMessage(
            "The phone number I provide is assigned to a deliveryman (deliveryman role) so it cannot manager (manager role)"),
        "hAddress": MessageLookupByLibrary.simpleMessage("Address"),
        "hAlias": MessageLookupByLibrary.simpleMessage("Alias"),
        "hChat": MessageLookupByLibrary.simpleMessage("Type your message"),
        "hEmail": MessageLookupByLibrary.simpleMessage("Email"),
        "hFullName": MessageLookupByLibrary.simpleMessage("Full name"),
        "hNoteProdcut":
            MessageLookupByLibrary.simpleMessage("Type a note for the product"),
        "hPassword": MessageLookupByLibrary.simpleMessage("Password"),
        "hPhone": MessageLookupByLibrary.simpleMessage("Phone number"),
        "hProductDescription":
            MessageLookupByLibrary.simpleMessage("Product description"),
        "hProductName": MessageLookupByLibrary.simpleMessage("Product name"),
        "hYourPhoneNumber": m6,
        "lAddedCart": MessageLookupByLibrary.simpleMessage("Added to cart"),
        "lAmount": MessageLookupByLibrary.simpleMessage("Amount"),
        "lClient": MessageLookupByLibrary.simpleMessage("Client"),
        "lClosed": MessageLookupByLibrary.simpleMessage("Closed"),
        "lDeliveryAddress":
            MessageLookupByLibrary.simpleMessage("Delivery address"),
        "lDeliveryFee": MessageLookupByLibrary.simpleMessage("Shipment"),
        "lDeliveryman": MessageLookupByLibrary.simpleMessage("Deliveryman"),
        "lFriday": MessageLookupByLibrary.simpleMessage("Friday"),
        "lHAmounValid": MessageLookupByLibrary.simpleMessage(
            "Amount to be refunded by credit card"),
        "lHBalanceValid": MessageLookupByLibrary.simpleMessage(
            "Balance to be able to take orders"),
        "lHMoneyValid": MessageLookupByLibrary.simpleMessage(
            "This amount automatically reduces the payment"),
        "lMonday": MessageLookupByLibrary.simpleMessage("Monday"),
        "lNewAddress": MessageLookupByLibrary.simpleMessage("New address"),
        "lNumber": MessageLookupByLibrary.simpleMessage("Number"),
        "lOrderBy": MessageLookupByLibrary.simpleMessage("Order by"),
        "lPayCash": MessageLookupByLibrary.simpleMessage("Pay in cash"),
        "lPayMoney": MessageLookupByLibrary.simpleMessage("Pay by credit card"),
        "lPaymentMethods":
            MessageLookupByLibrary.simpleMessage("Payment methods"),
        "lPrice": MessageLookupByLibrary.simpleMessage("Price"),
        "lProduct": MessageLookupByLibrary.simpleMessage("Product"),
        "lSaturday": MessageLookupByLibrary.simpleMessage("Saturday"),
        "lSearch": MessageLookupByLibrary.simpleMessage("Search"),
        "lSelect": MessageLookupByLibrary.simpleMessage("Select"),
        "lStatusOrderAssigned": MessageLookupByLibrary.simpleMessage(
            "🛵 The delivery man is on his way to pick up your order"),
        "lStatusOrderCancelled": MessageLookupByLibrary.simpleMessage(
            "🥺 Oops. Sorry, but the order has been cancelled. Please rate your experience"),
        "lStatusOrderDelivered": MessageLookupByLibrary.simpleMessage(
            "🥳 Thank you for choosing us. Please rate your experience"),
        "lStatusOrderQualified":
            MessageLookupByLibrary.simpleMessage("Thank you for choosing us"),
        "lStatusOrderReturned": MessageLookupByLibrary.simpleMessage(
            "🔎 Looking for another delivery person"),
        "lStatusOrderStarted": MessageLookupByLibrary.simpleMessage(
            "👨🏼‍🍳 The restaurant is preparing your order"),
        "lStatusOrderTaken": MessageLookupByLibrary.simpleMessage(
            "💚 The delivery man already has your order"),
        "lSunday": MessageLookupByLibrary.simpleMessage("Sunday"),
        "lTMoneyValid": MessageLookupByLibrary.simpleMessage(
            "Money. Valid only with credit card"),
        "lThursday": MessageLookupByLibrary.simpleMessage("Thursday"),
        "lTotal": MessageLookupByLibrary.simpleMessage("Total"),
        "lTuesday": MessageLookupByLibrary.simpleMessage("Tuesday"),
        "lWednesday": MessageLookupByLibrary.simpleMessage("Wednesday"),
        "lselectCategory":
            MessageLookupByLibrary.simpleMessage("Select a category"),
        "lselectPayment":
            MessageLookupByLibrary.simpleMessage("Select a payment method"),
        "mChargeNotVoided": MessageLookupByLibrary.simpleMessage(
            "The charge could not be voided; the amount was added to your balance."),
        "mChargeVoided": MessageLookupByLibrary.simpleMessage(
            "The charge to your card was voided."),
        "mDCancelOrder": m7,
        "mDConfirmOrder": MessageLookupByLibrary.simpleMessage(
            "Confirm that you have picked up the order"),
        "mDFinish":
            MessageLookupByLibrary.simpleMessage("Please rate the client"),
        "mDLogoutSession": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to log out?"),
        "mDStoreClosed": MessageLookupByLibrary.simpleMessage(
            "This store is closed, you can view their products but you will not be able to make a purchase until the store is open"),
        "mEither": MessageLookupByLibrary.simpleMessage("either"),
        "mIncorrectLogin": MessageLookupByLibrary.simpleMessage(
            "Incorrect username or password"),
        "mNothingToPay": MessageLookupByLibrary.simpleMessage(
            "There are no products to pay for in this order."),
        "lSubtotal": MessageLookupByLibrary.simpleMessage("Subtotal"),
        "mPriceChanged": m11,
        "mProductsUnavailable": MessageLookupByLibrary.simpleMessage(
            "Some products are no longer available and were removed from your cart."),
        "mChargeInBalance": MessageLookupByLibrary.simpleMessage(
            "The charge to your card was added to your balance."),
        "mOtherCompanyInCart": m12,
        "bEmptyAndAdd": MessageLookupByLibrary.simpleMessage("Empty and add"),
        "mSeveralCompanies": MessageLookupByLibrary.simpleMessage(
            "Your cart has products from several companies. Keep only one company\'s products to pay."),
        "mPartialAmountInBalance": MessageLookupByLibrary.simpleMessage(
            "The amount of the order that was not placed was added to your balance."),
        "mRAddressRemoved":
            MessageLookupByLibrary.simpleMessage("Address removed"),
        "mRChangesMadeCorrectly":
            MessageLookupByLibrary.simpleMessage("Changes made correctly"),
        "mRConfirmOrde": MessageLookupByLibrary.simpleMessage(
            "Cool. We notify that you have picked up the order"),
        "mRStoreCongratulations": MessageLookupByLibrary.simpleMessage(
            "Congratulations, you have successfully registered your store. Now create your products and start selling"),
        "mRTopUpBalance": m8,
        "mRecoverAccount": m9,
        "mRinsufficientBalance": MessageLookupByLibrary.simpleMessage(
            "Insufficient funds. Please top up your balance"),
        "mRorderFulfilled": MessageLookupByLibrary.simpleMessage(
            "Oops, the request has already been fulfilled"),
        "mSomeStoresClosed": MessageLookupByLibrary.simpleMessage(
            "Some stores in your cart are closed; their products are not included in this payment."),
        "mStoreClosedNoCharge": MessageLookupByLibrary.simpleMessage(
            "The store is closed; you were not charged."),
        "sFeatured": MessageLookupByLibrary.simpleMessage("People love them"),
        "sSlideApply": MessageLookupByLibrary.simpleMessage("Slide to apply"),
        "sTCategory":
            MessageLookupByLibrary.simpleMessage("Filter by category"),
        "sTCompanyPopular":
            MessageLookupByLibrary.simpleMessage("You can\'t miss them"),
        "sTCompanyTop":
            MessageLookupByLibrary.simpleMessage("You have to try them"),
        "sTOrders": MessageLookupByLibrary.simpleMessage("on its way"),
        "tAbout": MessageLookupByLibrary.simpleMessage("About"),
        "tAddress": MessageLookupByLibrary.simpleMessage("Address"),
        "tAddresses": MessageLookupByLibrary.simpleMessage("Addresses"),
        "tAppBarOrders": MessageLookupByLibrary.simpleMessage("Orders"),
        "tCartSummary": MessageLookupByLibrary.simpleMessage(
            "Summary & Address of delivery"),
        "tCategories": MessageLookupByLibrary.simpleMessage("Categories"),
        "tCloseTo": m10,
        "tClosingTime": MessageLookupByLibrary.simpleMessage("CLOSING TIME"),
        "tCompanyPopular":
            MessageLookupByLibrary.simpleMessage("Most purchased"),
        "tCompanyTop": MessageLookupByLibrary.simpleMessage("The best rated"),
        "tFeatured": MessageLookupByLibrary.simpleMessage("Featured"),
        "tMyOrder": MessageLookupByLibrary.simpleMessage("My order"),
        "tNotifications": MessageLookupByLibrary.simpleMessage("Notifications"),
        "tOpeningTime": MessageLookupByLibrary.simpleMessage("OPENING TIME"),
        "tOrders": MessageLookupByLibrary.simpleMessage("🛵"),
        "tPetitions": MessageLookupByLibrary.simpleMessage("Petitions"),
        "tPetitionsHistory": MessageLookupByLibrary.simpleMessage("History"),
        "tRegisterStore":
            MessageLookupByLibrary.simpleMessage("Register your store"),
        "tRequests": MessageLookupByLibrary.simpleMessage("Requests"),
        "tRequestsHistory": MessageLookupByLibrary.simpleMessage("History"),
        "tStore": MessageLookupByLibrary.simpleMessage("Products"),
        "tStores": MessageLookupByLibrary.simpleMessage("My stores"),
        "tTStore": MessageLookupByLibrary.simpleMessage("Only for you"),
        "tTopUpBalance": MessageLookupByLibrary.simpleMessage("Top up balance"),
        "tWelcome": MessageLookupByLibrary.simpleMessage(
            "Tell us from which location we show you the best restaurants"),
        "tab1": MessageLookupByLibrary.simpleMessage("Stores"),
        "tab2": MessageLookupByLibrary.simpleMessage("On its way")
      };
}
