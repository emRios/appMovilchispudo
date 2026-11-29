import 'package:planck/constants/status_constant.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/order_model.dart';

// returnedByDeliveryman: the order is started again because the deliveryman
// who accepted it cancelled, so the client is told that another one is being
// looked for instead of the usual started label.
String statusOrderLabel(int status, {bool returnedByDeliveryman = false}) {
  switch (status) {
    case StatusOrder.started:
      return returnedByDeliveryman
          ? S.current.lStatusOrderReturned
          : S.current.lStatusOrderStarted;
    case StatusOrder.assigned:
      return S.current.lStatusOrderAssigned;
    case StatusOrder.taken:
      return S.current.lStatusOrderTaken;
    case StatusOrder.delivered:
      return S.current.lStatusOrderDelivered;
    case StatusOrder.cancelled:
      return S.current.lStatusOrderCancelled;
    case StatusOrder.qualified:
      return S.current.lStatusOrderQualified;
    default:
      return 'Unknown';
  }
}

// Label the client sees for one of their orders.
String clientOrderStatusLabel(OrderModel order) => statusOrderLabel(
    order.status,
    returnedByDeliveryman: order.isReturnedByDeliveryman);
