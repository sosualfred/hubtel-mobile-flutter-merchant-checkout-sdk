import 'package:material_ui/material_ui.dart';

import '../core_ui.dart';

extension WidgetExtensions on StatefulWidget {
  void showLoadingDialog({
    required BuildContext context,
    required String text,
  }) {
    loadingDialog(context, loadingText: text);
  }
}
