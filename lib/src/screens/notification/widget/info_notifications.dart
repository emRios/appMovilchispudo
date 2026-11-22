import 'package:flutter/material.dart';
import 'package:planck/src/models/notification_model.dart';

class InfoNotifications extends StatelessWidget {
  const InfoNotifications({
    Key? key,
    required this.height,
    required this.notification,
  }) : super(key: key);

  final double height;
  final NotificationModel notification;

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
            // Fixed-height card: the main text keeps up to two lines and the
            // hint takes only the remaining space, so nothing overflows.
            Text(
              notification.detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 15.0),
            Expanded(
              child: Text(
                notification.hint,
                overflow: TextOverflow.fade,
                style: const TextStyle(color: Colors.blueGrey, fontSize: 12.0),
              ),
            ),
            const SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }
}
