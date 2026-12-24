class PaymentInitResult {
  final int paymentId;
  final String transactionReference;
  final String paymentUrl;
  final int gateway;

  const PaymentInitResult({
    required this.paymentId,
    required this.transactionReference,
    required this.paymentUrl,
    required this.gateway,
  });

  factory PaymentInitResult.fromJson(Map<String, dynamic> json) {
    return PaymentInitResult(
      paymentId: _parseInt(json['payment_Id']),
      transactionReference: json['transaction_Reference']?.toString() ?? '',
      paymentUrl: json['payment_Url']?.toString() ?? '',
      gateway: _parseInt(json['gateway']),
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
