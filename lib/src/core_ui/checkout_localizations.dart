import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

/// Gives [child] the localizations material_ui widgets need when the host app
/// has none, as in apps still using `package:flutter/material.dart`.
class CheckoutLocalizations extends StatelessWidget {
  const CheckoutLocalizations({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final provided = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    if (provided != null) return child;

    // English only, like every other string in the SDK.
    return Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: child,
    );
  }
}

/// The route for every SDK screen. Screens are built on the host app's
/// navigator, so each one needs its own [CheckoutLocalizations].
class CheckoutPageRoute<T> extends MaterialPageRoute<T> {
  CheckoutPageRoute({required WidgetBuilder builder})
    : super(builder: (_) => _localized(builder));
}

/// [showDialog] with [CheckoutLocalizations] around the dialog.
Future<T?> showCheckoutDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => _localized(builder),
  );
}

Widget _localized(WidgetBuilder builder) =>
    CheckoutLocalizations(child: Builder(builder: builder));
