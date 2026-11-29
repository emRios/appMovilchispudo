import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/generated/l10n.dart';

// Credit switch of the summary, on by default. In cash it is shown off and
// disabled: cash and credit are not combined, the deliveryman collects the
// whole total and the credit is kept.
class CreditSwitch extends StatelessWidget {
  const CreditSwitch({
    Key? key,
    required this.credit,
    required this.useCredit,
    required this.typePayment,
    required this.onChanged,
  }) : super(key: key);

  final double credit;
  final bool useCredit;
  final int typePayment;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final bool cash = typePayment == TypesPayment.cash;
    // A space that does not break: the amount and the currency stay together.
    final String available =
        '${s.lCreditAvailable}: ${credit.toStringAsFixed(kCoinDecimals)} $kCoin';
    // The normal text color of the theme (light or dark): the default
    // subtitle color can barely be read on the tinted background.
    final TextStyle? subtitleStyle = Theme.of(context).textTheme.bodyMedium;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: kDefaultPadding * 0.5),
      decoration: BoxDecoration(
        color: kPrimaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SwitchListTile(
        secondary:
            const Icon(Icons.price_check_outlined, color: kPrimaryColor),
        title: Text(s.lUseCredit),
        subtitle: Text(cash ? '$available\n${s.lCreditNotWithCash}' : available,
            style: subtitleStyle),
        isThreeLine: cash,
        value: cash ? false : useCredit,
        onChanged: cash ? null : onChanged,
      ),
    );
  }
}
