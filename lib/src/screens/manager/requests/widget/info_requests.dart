import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/src/models/request_model.dart';

class InfoRequests extends StatelessWidget {
  const InfoRequests({
    Key? key,
    required this.height,
    required this.request,
  }) : super(key: key);

  final double height;
  final RequestModel request;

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
              request.user.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 15.0),
            // Fixed-height card: the address takes only the remaining space.
            Expanded(
              child: Text(
                request.store.address,
                overflow: TextOverflow.fade,
                style: const TextStyle(color: Colors.blueGrey, fontSize: 12.0),
              ),
            ),
            Row(
              children: [
                // The total shrinks only if it does not fit (large system
                // font), so it is always shown whole and never overflows.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                          '${(request.total).toStringAsFixed(kCoinDecimals)} $kCoin',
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
