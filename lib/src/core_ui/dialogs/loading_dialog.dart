import 'package:material_ui/material_ui.dart';

import '../core_ui.dart';

void loadingDialog(BuildContext context, {String? loadingText}) {
  showCheckoutDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(7.0)),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: 40,
            width: 40,
            child: CheckoutLoadingIndicator(
              loaderColor: ThemeConfig.themeColor,
            ),
          ),
          const SizedBox(height: 15),
          Text(loadingText ?? 'Loading...', style: AppTextStyle.body2()),
        ],
      ),
    ),
  );
}
