import 'payment_models.dart';

abstract interface class PaymentExecutionAdapter {
  Future<PaymentCapability> checkCapability({
    required PaymentKind kind,
    required String sourceAccountId,
  });

  /// Creates an intent on the backend. This must not move money by itself.
  Future<PaymentIntent> createIntent({
    required PaymentKind kind,
    required String sourceAccountId,
    required int amountInCents,
    required String idempotencyKey,
  });

  /// Starts an authorized provider flow or opens a verified bank destination.
  /// Returning from an external app is NOT proof of payment completion.
  Future<void> startExecution({
    required PaymentIntent intent,
    required PaymentCapability capability,
  });

  /// Reads the authoritative status from the backend.
  Future<PaymentIntent> refreshStatus(String intentId);
}
