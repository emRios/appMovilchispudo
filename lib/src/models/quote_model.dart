import 'package:planck/constants/code_error_constant.dart';

double _toDouble(dynamic value) =>
    value is num ? value.toDouble() : double.parse(value.toString());

// One line of the quote, with the price and the total that the server
// calculates.
class QuoteLine {
  QuoteLine({
    required this.id,
    required this.name,
    required this.price,
    required this.number,
    required this.total,
    this.description = '',
    this.image = '',
    this.note = '',
  });

  int id;
  String name;
  String description;
  String image;
  double price;
  int number;
  double total;
  String note;

  factory QuoteLine.fromJson(Map<String, dynamic> json) => QuoteLine(
        id: json["id"],
        name: json["name"] ?? '',
        description: json["description"] ?? '',
        image: json["image"] ?? '',
        price: _toDouble(json["price"]),
        number: json["number"],
        total: _toDouble(json["total"]),
        note: json["note"] ?? '',
      );
}

// Breakdown of an order calculated by the server (POST client/market/quote,
// and "quote" of the 6003 answer of the purchase).
class QuoteModel {
  QuoteModel({
    required this.storeId,
    required this.products,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  int storeId;
  List<QuoteLine> products;
  double subtotal;
  double deliveryFee;
  double total;

  factory QuoteModel.fromJson(Map<String, dynamic> json) => QuoteModel(
        storeId: json["storeId"],
        products: List<QuoteLine>.from(
            json["products"].map((x) => QuoteLine.fromJson(x))),
        subtotal: _toDouble(json["subtotal"]),
        deliveryFee: _toDouble(json["deliveryFee"]),
        total: _toDouble(json["total"]),
      );

  // Null when the value is not a well formed quote.
  static QuoteModel? tryParse(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    try {
      return QuoteModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}

// Ids of the products that cannot be sold (6004).
List<int> readProductIds(dynamic json) =>
    json is List ? json.whereType<int>().toList() : <int>[];

class QuoteResponse {
  QuoteResponse(
      {this.quote, this.codeError = CodeError.none, List<int>? productIds})
      : productIds = productIds ?? [];

  QuoteModel? quote;
  int codeError;
  List<int> productIds;

  bool get isOk => quote != null;
}
