## 0.1.0

**Breaking changes**

- Requires Flutter 3.44 and Dart 3.12, or later.
- The screens are now built with [material_ui](https://pub.dev/packages/material_ui). Apps that still use
  `package:flutter/material.dart` keep working without changes, but their Material theme no longer reaches the checkout
  screens.
- Removed `CheckoutPaymentStatus` and `ThemeConfig.textTheme`, which nothing used, and the `accessToken` and `viewModel`
  fields of `CheckoutScreen`.

**Fixes**

- Merchants without every payment channel enabled can now pay with mobile money.
- `CheckoutScreen` no longer crashes when `themeConfig` is omitted.
- A card payment can be retried after it fails, with the same card. A saved card was sent without its number.
- Lost connections and timeouts now show a message instead of an empty dialog.
- Going back from the OTP screen closes the checkout, so that a client reference is not used twice (from Hubtel's SDK).
- Updated the USSD code shown on the OTP screen (from Hubtel's SDK).
- API keys, card details and customer details are no longer written to the log.

**Other changes**

- Bank pay-in slips are now created with `flutter_native_html_to_pdf`. The previous plugin, `html_to_pdf_plus`, stops
  building on future versions of Flutter.
- Updated all dependencies, and removed `animated_toggle_switch`, `flutter_remix`, `pdf` and `printing`.
- Documented the public API.

