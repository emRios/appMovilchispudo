import 'package:planck/constants/status_constant.dart';

class OrderModel {
  OrderModel({
    required this.id,
    required this.note,
    required this.address,
    required this.status,
    required this.products,
    required this.deliveryFee,
    required this.total,
    required this.location,
    required this.createdAt,
    required this.store,
    required this.notificationsClient,
    required this.payment,
    this.deliveryman,
    this.availableAt,
    this.scoreClient = 5,
  });

  int id;
  String note;
  String address;
  int status;
  List<Product> products;
  double deliveryFee;
  double total;
  Location location;
  DateTime createdAt;
  Store store;
  int notificationsClient;
  int payment;
  // Null while no deliveryman has accepted the order, or after the one who
  // accepted it cancelled.
  Deliveryman? deliveryman;
  // Since when the deliverymen can take the order: the creation date, or the
  // moment the deliveryman who took it cancelled. Null if the server does not
  // send it.
  DateTime? availableAt;
  double scoreClient;

  bool get hasDeliveryman => deliveryman != null;

  // The deliveryman who accepted the order cancelled it and it is waiting for
  // another one (the server returns it to started with a later availableAt).
  bool get isReturnedByDeliveryman =>
      status == StatusOrder.started &&
      !hasDeliveryman &&
      availableAt != null &&
      availableAt!.isAfter(createdAt);

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json["id"],
        note: json["note"],
        address: json["address"],
        status: json["status"],
        products: List<Product>.from(
            json["products"].map((x) => Product.fromJson(x))),
        deliveryFee: json["deliveryFee"].toDouble(),
        total: json["total"].toDouble(),
        location: Location.fromJson(json["location"]),
        createdAt: DateTime.parse(json["createdAt"]),
        store: Store.fromJson(json["store"]),
        notificationsClient: json["notificationsClient"],
        payment: json["payment"],
        deliveryman: json["deliveryman"] == null
            ? null
            : Deliveryman.fromJson(json["deliveryman"]),
        availableAt: json["availableAt"] == null
            ? null
            : DateTime.parse(json["availableAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "note": note,
        "address": address,
        "status": status,
        "products": List<dynamic>.from(products.map((x) => x.toJson())),
        "deliveryFee": deliveryFee,
        "total": total,
        "location": location.toJson(),
        "createdAt": createdAt.toIso8601String(),
        "notificationsClient": notificationsClient,
        "store": store.toJson(),
        "payment": payment,
        "deliveryman": deliveryman == null ? null : deliveryman!.toJson(),
        "availableAt": availableAt?.toIso8601String(),
        "scoreClient": scoreClient,
      };
}

class Deliveryman {
  Deliveryman({
    required this.id,
    required this.fullName,
    required this.image,
  });

  int id;
  String fullName;
  String image;

  factory Deliveryman.fromJson(Map<String, dynamic> json) => Deliveryman(
        id: json["id"],
        fullName: json["fullName"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "fullName": fullName,
        "image": image,
      };
}

class Location {
  Location({
    required this.x,
    required this.y,
  });

  double x;
  double y;

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        x: json["x"].toDouble(),
        y: json["y"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "x": x,
        "y": y,
      };
}

class Product {
  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.number,
    required this.total,
  });

  int id;
  String name;
  String description;
  double price;
  String image;
  int number;
  double total;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        price: json["price"].toDouble(),
        image: json["image"],
        number: json["number"],
        total: json["total"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "price": price,
        "image": image,
        "number": number,
        "total": total,
      };
}

class Store {
  Store({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    required this.company,
  });

  int id;
  String name;
  String address;
  Location location;
  Company company;

  factory Store.fromJson(Map<String, dynamic> json) => Store(
        id: json["id"],
        name: json["name"],
        address: json["address"],
        location: Location.fromJson(json["location"]),
        company: Company.fromJson(json["company"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "location": location.toJson(),
        "company": company.toJson(),
      };
}

class Company {
  Company({required this.image, required this.marker});

  String image;
  String marker;

  factory Company.fromJson(Map<String, dynamic> json) =>
      Company(image: json["image"], marker: json["marker"]);

  Map<String, dynamic> toJson() => {
        "image": image,
        "marker": marker,
      };
}
