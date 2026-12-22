import 'package:material_ui/material_ui.dart';
import '/src/utils/utils.dart';
import '/src/core_ui/core_ui.dart';

class PaymentCardHorizontalInfo extends StatelessWidget {
  const PaymentCardHorizontalInfo({
    super.key,
    required this.detail,
    required this.value,
  });

  final String detail;
  final double? value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          detail,
          style: AppTextStyle.body2().copyWith(
            color: HubtelColors.neutral.shade900,
          ),
        ),
        Text(
          value?.formatMoney() ?? '0.00',
          style: AppTextStyle.body2().copyWith(
            color: HubtelColors.neutral.shade900,
          ),
        ),
      ],
    );
  }
}
