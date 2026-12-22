import 'package:hubtel_merchant_checkout_sdk/hubtel_merchant_checkout_sdk.dart';
import 'package:material_ui/material_ui.dart';

// Pass your own credentials when running the example:
//
//   flutter run --dart-define=HUBTEL_MERCHANT_ID=... \
//               --dart-define=HUBTEL_API_KEY=...
const merchantId = String.fromEnvironment('HUBTEL_MERCHANT_ID');
const apiKey = String.fromEnvironment('HUBTEL_API_KEY');

void main() {
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String status = 'Not paid yet';

  Future<void> pay() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          purchaseInfo: PurchaseInfo(
            amount: 0.1,
            customerPhoneNumber: '0541234567',
            purchaseDescription: 'Camera',
            // Every checkout needs a reference that was never used before.
            clientReference: '${DateTime.now().microsecondsSinceEpoch}',
          ),
          configuration: HubtelCheckoutConfiguration(
            merchantID: merchantId,
            merchantApiKey: apiKey,
            callbackUrl: 'https://example.com/hubtel-callback',
          ),
          themeConfig: ThemeConfig(primaryColor: Colors.black),
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      status = result is CheckoutCompletionStatus
          ? result.status.name
          : 'Closed without a status';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hubtel checkout')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status),
            const SizedBox(height: 16),
            FilledButton(onPressed: pay, child: const Text('Pay GHS 0.10')),
          ],
        ),
      ),
    );
  }
}
