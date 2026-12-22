import 'package:material_ui/material_ui.dart';

import '../core_ui.dart';

class HBRoundedDialog extends StatelessWidget {
  final double? borderRadius;

  final Widget widget;

  final EdgeInsetsGeometry? padding;

  const HBRoundedDialog({
    super.key,
    required this.widget,
    this.borderRadius,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: Dimens.paddingMedium,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 16),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16.0),
        child: widget,
      ),
    );
  }
}
