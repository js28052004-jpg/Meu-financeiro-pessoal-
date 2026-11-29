enum PaymentKind { pix, bill, transfer }

enum PaymentExecutionMode { inApp, bankRedirect, unavailable }

enum PaymentStatus {
  draft,
  awaitingReview,
  awaitingAuthorization,
  processing,
  awaitingConfirmation,
  completed,
  rejected,
  cancelled,
  expired,
  failed,
  reversed,
}

class PaymentCapability {
  const PaymentCapability({
    required this.mode,
    required this.reason,
    this.providerName,
  });

  final PaymentExecutionMode mode;
  final String reason;
  final String? providerName;
}

class PaymentIntent {
  const PaymentIntent({
    required this.id,
    required this.kind,
    required this.amountInCents,
    required this.status,
    required this.idempotencyKey,
  });

  final String id;
  final PaymentKind kind;
  final int amountInCents;
  final PaymentStatus status;
  final String idempotencyKey;
}
