import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/src/models/product_model.dart';

class InfoProduct extends StatelessWidget {
  const InfoProduct({
    Key? key,
    required this.height,
    required this.product,
  }) : super(key: key);

  final double height;
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: height,
        padding: const EdgeInsets.only(left: 10.0, top: 3.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 15.0),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 15.0),
            Expanded(
              child: Text(
                product.description,
                overflow: TextOverflow.fade,
                style: const TextStyle(color: Colors.blueGrey, fontSize: 12.0),
              ),
            ),
            Row(
              children: [
                // The price shrinks only if it does not fit (large system
                // font), so it is always shown whole and never overflows.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                          '${(product.price).toStringAsFixed(kCoinDecimals)} $kCoin',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 15.0),
              ],
            ),
            const SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }
}
