import 'package:material_ui/material_ui.dart';

import 'core_ui.dart';

class CheckoutLoadingIndicator extends StatelessWidget {
  final Color? loaderColor;
  final double strokeWidth;

  const CheckoutLoadingIndicator({
    super.key,
    this.loaderColor,
    this.strokeWidth = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator(
      strokeWidth: strokeWidth,
      color: loaderColor ?? HubtelColors.teal.shade500,
    );
  }
}

class PageLoadingIndicator extends StatelessWidget {
  final Color? loaderColor;
  final double strokeWidth;

  const PageLoadingIndicator({
    super.key,
    this.loaderColor,
    this.strokeWidth = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HubtelColors.white,
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          color: loaderColor ?? HubtelColors.teal.shade500,
        ),
      ),
    );
  }
}
