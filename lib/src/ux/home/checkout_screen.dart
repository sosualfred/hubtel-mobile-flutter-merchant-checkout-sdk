import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core_ui/core_ui.dart';
import '../../extensions/widget_extensions.dart';
import '../../network_manager/network_manager.dart';
import '../../platform/models/models.dart';
import '../view_model/checkout_view_model.dart';
import 'checkout_home_screen.dart';

/// The Hubtel checkout, from choosing a payment method to the final status.
///
/// Push it as a route. It pops with a [CheckoutCompletionStatus], or with
/// `null` if the customer leaves before a status is known:
///
/// ```dart
/// final result = await Navigator.push(
///   context,
///   MaterialPageRoute(
///     builder: (context) => CheckoutScreen(
///       purchaseInfo: purchaseInfo,
///       configuration: configuration,
///     ),
///   ),
/// );
/// ```
class CheckoutScreen extends StatefulWidget {
  /// Creates a checkout for [purchaseInfo], paid to the merchant in
  /// [configuration].
  CheckoutScreen({
    super.key,
    required this.purchaseInfo,
    required this.configuration,
    this.savedBankCards,
    this.themeConfig,
  }) {
    CheckoutRequirements.customerMsisdn = purchaseInfo.customerMsisdn;
    CheckoutRequirements.apiKey = configuration.merchantApiKey;
    CheckoutRequirements.merchantId = configuration.merchantID;
    CheckoutRequirements.callbackUrl = configuration.callbackUrl;
  }

  /// What the customer is paying for.
  final PurchaseInfo purchaseInfo;

  /// The merchant account that receives the payment.
  final HubtelCheckoutConfiguration configuration;

  /// The checkout's colors. Defaults to Hubtel teal.
  final ThemeConfig? themeConfig;

  /// Cards to offer in addition to those the customer saved on this device.
  final List<BankCardData>? savedBankCards;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final Future<UiResult<ChannelFetchResponse>> result = CheckoutViewModel()
      .fetchChannels();

  @override
  Widget build(BuildContext context) {
    ThemeConfig.themeColor =
        widget.themeConfig?.primaryColor ?? HubtelColors.teal;
    return CheckoutLocalizations(
      child: ChangeNotifierProvider(
        create: (_) => CheckoutViewModel(),
        child: ColoredBox(
          color: Colors.white,
          child: FutureBuilder(
            future: result,
            builder: (context, snapshot) {
              final channels = snapshot.data;
              if (channels == null) {
                return Center(
                  child: CircularProgressIndicator(
                    color: ThemeConfig.themeColor,
                  ),
                );
              }
              if (channels.state != UiState.success) {
                return getErrorDialog(
                  message: "Something went wrong while configuring business",
                  context: context,
                );
              }
              return CheckoutHomeScreen(
                checkoutPurchase: widget.purchaseInfo,
                businessInfo:
                    channels.data?.getBusinessInfo() ??
                    BusinessInfo(businessName: '', businessImageUrl: ''),
                themeConfig: widget.themeConfig,
                savedBankCards: widget.savedBankCards,
              );
            },
          ),
        ),
      ),
    );
  }
}
