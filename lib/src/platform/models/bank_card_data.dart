import 'dart:convert';

import '../../network_manager/serializable.dart';

/// A bank card the customer can pay with.
class BankCardData implements Serializable {
  /// Creates a bank card.
  BankCardData({this.cardNumber, this.cardExpiryDate, this.cvv});

  /// Creates a bank card from the map returned by [toMap].
  factory BankCardData.fromJson(Map<String, dynamic>? json) {
    return BankCardData(
      cardNumber: json?["cardNumber"],
      cardExpiryDate: json?["cardExpiryDate"],
      cvv: json?["cvv"],
    );
  }

  /// Creates a bank card from the JSON returned by [toString].
  static BankCardData fromString(String? string) {
    return BankCardData.fromJson(jsonDecode(string ?? ""));
  }

  /// The card number, digits only.
  String? cardNumber;

  /// The expiry date as `MM/YY`.
  String? cardExpiryDate;

  /// The three-digit security code.
  String? cvv;

  /// The card as JSON, including its full number and [cvv]. Do not log it.
  @override
  String toString() {
    return jsonEncode(toMap());
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "cardNumber": cardNumber,
      "cardExpiryDate": cardExpiryDate,
      "cvv": cvv,
    };
  }
}
