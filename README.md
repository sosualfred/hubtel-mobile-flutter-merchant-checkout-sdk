# Hubtel Merchant Checkout SDK - Flutter

> [!NOTE]
> This is a fork from [https://github.com/hubtel/hubtel-mobile-flutter-merchant-checkout-sdk.git](https://github.com/hubtel/hubtel-mobile-flutter-merchant-checkout-sdk.git) to fix build not working on android.

Ready-made checkout screens for accepting mobile money, bank card, wallet and bank payments through Hubtel in your
Flutter app.

Requires Flutter 3.44 or later.

## Installation

```bash
flutter pub add hubtel_merchant_checkout_sdk
```

### Apps that still use `package:flutter/material.dart`

From 0.1.0 the SDK is built with [material_ui](https://pub.dev/packages/material_ui), the new home of Flutter's Material
widgets. It works in apps that have not migrated yet, with nothing to set up. Your app's Material theme does not reach
the checkout screens until you migrate; use `ThemeConfig` for their color.

## Getting Started

| Properties | Explanation |
|--|--|
|**`HubtelCheckoutConfiguration`**|is an object used for payment processing with Hubtel Checkout service. It enables merchants to set their identification, specify a callback URL for payment notifications, and secure transactions with a merchant API key.|
| **`merchantID`** (required)|given to the merchant to use the sdk. This is one of three parameters to be passed to the `configuration` object.|
| **`merchantApiKey`** (required)|Base64 encoded string of the merchant's API id and key. Also passed to the `configuration` object.|
| **`callbackUrl`** (required)| A url provided by the merchant in order to be able to listen for callbacks from the payment api to know the status of payments. Also passed to the `configuration` object.|
|**`PurchaseInfo`**|Information about the purchase to process. Details are given below.|
| **`amount`** (required) | The price of the item or service the customer is trying to purchase from.|
| **`customerPhoneNumber`** (required) | A required mobile number of the customer purchasing the item.|
| **`purchaseDescription`** (required)| A description attached to the purchase.|
| **`clientReference`** (required)| Your unique reference for the payment. Use a new one for every checkout.|
| **`ThemeConfig`**|Lets you pass a `primaryColor` that the checkout adopts.|

## Integration

1. Add the package to your app as described above.
2. Import the package in the screen you want to implement the checkout like so:

```dart
import 'package:hubtel_merchant_checkout_sdk/hubtel_merchant_checkout_sdk.dart';
```

3. Create a `HubtelCheckoutConfiguration` object, like so:

```dart
final hubtelConfig = HubtelCheckoutConfiguration(
  merchantApiKey: 'YOUR_BASE64_API_KEY',
  merchantID: 'YOUR_MERCHANT_ID',
  callbackUrl: 'https://example.com/hubtel-callback',
);
```

4. Create a `PurchaseInfo` object, like so:

```dart
final purchaseInfo = PurchaseInfo(
  amount: 0.1,
  customerPhoneNumber: '0541234567',
  clientReference: const Uuid().v4(),
  purchaseDescription: 'Camera',
);
```

Note that `Uuid().v4()` is agnostic of this package, it's given by the uuid package available on `pub.dev`.

5. You may optionally create a `ThemeConfig` object like so:

```dart
final themeConfig = ThemeConfig(primaryColor: Colors.black);
```

6. On your pay button, for example, having all necessary configurations set, navigate to the `CheckoutScreen` like so:

```dart
final result = await Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) {
      return CheckoutScreen(
        purchaseInfo: purchaseInfo,
        configuration: hubtelConfig,
        themeConfig: themeConfig,
      );
    },
  ),
);

if (result is CheckoutCompletionStatus) {
  // Check result.status. Confirm the payment on your server before delivering.
}
```

### PaymentStatus Cases

The `UnifiedCheckoutPaymentStatus` is an enum displaying the status of payment. It contains the following cases:

- `userCancelledPayment`: When the user closes the checkout page without completing a transaction.
- `paymentFailed`: When the user performs a transaction but payment fails.
- `paymentSuccess`: When the user finally pays successfully.
- `unknown`: Not returned at the moment.
- `pending`: when the user performs a bank pay transaction and receipt is successfully downloaded.

The result is `null` if the user leaves before a status is known, for example by cancelling after a payment attempt. That
payment can still go through, so check it on your server.

## Screenshots

![Fig. 01](https://firebasestorage.googleapis.com/v0/b/newagent-b6906.appspot.com/o/hubtel-mobile-checkout-ios-sdk-image.png?alt=media&token=376d90ab-c416-42a0-8b99-69028378ff72)
