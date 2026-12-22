import 'package:material_ui/material_ui.dart';

import '/src/utils/custom_expansion_widget.dart' as custom_expansion;

import '../core_ui/core_ui.dart';
import '../resources/resources.dart';
import 'custom_components.dart';

class BankPayExpansionTile extends StatefulWidget {
  const BankPayExpansionTile({
    super.key,
    required this.controller,
    required this.onExpansionChanged,
    required this.isSelected,
  });

  final custom_expansion.ExpansionTileController controller;
  final void Function(bool)? onExpansionChanged;
  final bool isSelected;

  // final double value;

  @override
  State<BankPayExpansionTile> createState() => _BankPayExpansionTileState();
}

class _BankPayExpansionTileState extends State<BankPayExpansionTile> {
  @override
  Widget build(BuildContext context) {
    return custom_expansion.ExpansionTile(
      controller: widget.controller,
      headerBackgroundColor: widget.isSelected
          ? ThemeConfig.themeColor.withValues(alpha: 0.3)
          : Colors.transparent,
      onExpansionChanged: widget.onExpansionChanged,
      maintainState: true,
      title: Text(CheckoutStrings.cashOrCheque, style: AppTextStyle.body2()),
      expandedAlignment: Alignment.topLeft,
      // childrenPadding: const EdgeInsets.symmetric(
      //   horizontal: Dimens.paddingDefault,
      //   vertical: Dimens.paddingDefault,
      // ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppImageWidget.local(
            image: const AssetImage(CheckoutDrawables.bankPay),
            width: Dimens.seventyFive,
            height: Dimens.seventyFive,
            boxFit: BoxFit.contain,
            borderRadius: 0,
          ),
        ],
      ),
      leading: CustomRadioIndicator(isSelected: widget.isSelected),
      leadingWidth: Dimens.iconMedium,
      titleAlignment: ListTileTitleAlignment.center,
    );
  }
}
