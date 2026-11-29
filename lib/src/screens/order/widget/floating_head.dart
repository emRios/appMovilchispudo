import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/common/status_label.dart';
import 'package:planck/src/models/order_model.dart';
import 'package:planck/src/widgets/avatar_image.dart';

// Receives the order and the tap action instead of the whole OrderController,
// so it can be tested without Firebase or the map.
class FloatingHead extends StatelessWidget {
  const FloatingHead({
    Key? key,
    required this.order,
    required this.onTap,
  }) : super(key: key);

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final deliveryman = order.deliveryman;
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        margin: const EdgeInsets.all(20),
        // Pill-shaped card, at least 92 high and taller if a large system
        // font needs it, so the texts never overflow.
        constraints: const BoxConstraints(minHeight: 92),
        // The right padding keeps the texts away from the rounded end.
        padding: const EdgeInsets.fromLTRB(16, 14, 32, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(60)),
          boxShadow: [
            BoxShadow(
                color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: <Widget>[
            GestureDetector(
              onTap: onTap,
              child: SizedBox(
                width: 60,
                height: 60,
                // Without a deliveryman no one is shown: an icon tells whether
                // the order is being prepared or another deliveryman is sought.
                child: deliveryman == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPrimaryColor.withOpacity(0.12),
                        ),
                        child: Icon(
                          order.isReturnedByDeliveryman
                              ? Icons.search
                              : Icons.storefront_outlined,
                          color: kPrimaryColor,
                          size: 30,
                        ),
                      )
                    : ClipOval(
                        child:
                            AvatarImage(image: deliveryman.image, width: 60)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              // The background is always white: the texts must be dark even
              // with the dark theme, whose default text color is light.
              child: DefaultTextStyle.merge(
                style: const TextStyle(
                    color: Colors.black87, fontSize: 14, height: 1.25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (deliveryman != null) ...[
                      Text(S.of(context).lOrderBy,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black54)),
                      Text(deliveryman.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                    ],
                    // Without a deliveryman the status is the main text.
                    Text(clientOrderStatusLabel(order),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: deliveryman == null
                            ? const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)
                            : null),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
