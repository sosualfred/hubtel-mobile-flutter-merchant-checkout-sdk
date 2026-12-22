/// The merchant account a checkout pays into.
class HubtelCheckoutConfiguration {
  /// Creates a merchant configuration.
  HubtelCheckoutConfiguration({
    required this.merchantID,
    required this.callbackUrl,
    required this.merchantApiKey,
  });

  /// The merchant ID issued by Hubtel.
  String merchantID;

  /// The URL Hubtel calls with the status of each payment.
  String callbackUrl;

  /// The Base64 encoding of the merchant's `apiId:apiKey`.
  String merchantApiKey;
}
