class FeeModel {
  FeeModel({
    required this.name,
    required this.marker,
    required this.image,
    required this.storeId,
    required this.companyId,
    required this.deliveryfee,
  });

  String name;
  String marker;
  String image;
  int storeId;
  int companyId;
  double deliveryfee;

  factory FeeModel.fromJson(Map<String, dynamic> json) => FeeModel(
        name: json["name"],
        marker: json["marker"],
        image: json["image"],
        storeId: json["store_id"],
        companyId: json["companyId"],
        deliveryfee: json["deliveryfee"].toDouble(),
      );

  // The delivery cost returns every open store of the company; the order goes
  // to the one with the lowest fee (with a tie, the first one returned).
  static FeeModel? cheapest(List<FeeModel> fees) {
    FeeModel? best;
    for (var fee in fees) {
      if (best == null || fee.deliveryfee < best.deliveryfee) best = fee;
    }
    return best;
  }

  Map<String, dynamic> toJson() => {
        "name": name,
        "marker": marker,
        "image": image,
        "storeId": storeId,
        "companyId": companyId,
        "deliveryfee": deliveryfee,
      };
}
