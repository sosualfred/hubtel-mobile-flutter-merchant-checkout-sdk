/// How a checkout ended.
enum UnifiedCheckoutPaymentStatus {
  /// The customer tried to pay and the payment failed.
  paymentFailed,

  /// The payment succeeded.
  paymentSuccess,

  /// A bank payment slip was issued and still has to be paid.
  pending,

  /// Not returned at the moment. A `CheckoutScreen` pops with `null` when the
  /// outcome of the payment is not known.
  unknown,

  /// The customer left the checkout without paying.
  userCancelledPayment,
}

/// The result a `CheckoutScreen` pops with.
class CheckoutCompletionStatus {
  /// Creates a checkout result.
  CheckoutCompletionStatus({
    required this.status,
    required this.transactionId,
    this.paymentChannel,
    this.paymentType,
  });

  /// How the checkout ended.
  UnifiedCheckoutPaymentStatus status;

  /// The kind of payment used, such as `momo` or `card`.
  String? paymentType;

  /// The Hubtel channel used, such as `mtn-gh`.
  String? paymentChannel;

  /// Hubtel's ID for the transaction, or an empty string if there is none.
  String transactionId;
}
