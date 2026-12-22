import '../../extensions/string_extensions.dart';

/// What the customer is paying for.
class PurchaseInfo {
  /// Creates the details of a purchase.
  PurchaseInfo({
    required this.amount,
    required this.customerPhoneNumber,
    required this.purchaseDescription,
    required this.clientReference,
  });

  /// The price in Ghana cedis, before fees.
  double amount;

  /// The customer's phone number, such as `0541234567`.
  String customerPhoneNumber;

  /// A description of the purchase.
  String purchaseDescription;

  /// Your unique reference for this payment. Use a new one for every checkout.
  String clientReference;

  /// [customerPhoneNumber] in international format, such as `233541234567`.
  String get customerMsisdn =>
      customerPhoneNumber.generateFormattedPhoneNumber();
}
