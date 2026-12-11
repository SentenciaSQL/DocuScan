enum Entitlement {
  coreScanning,
  corePdf,
  coreEditing,
  coreOcr,
  localStorage,
  basicOrganization,
  advancedCompression,
  advancedEnhancement,
  batchOcr,
  advancedOrganization,
  cloudSync,
  extraExportFormats,
  advancedPdfTools,
}

class SubscriptionSnapshot {
  const SubscriptionSnapshot({
    required this.tierId,
    required this.entitlements,
  });

  final String tierId;
  final Set<Entitlement> entitlements;

  bool has(Entitlement entitlement) => entitlements.contains(entitlement);
}

abstract final class SubscriptionTiers {
  static const free = 'free';
  static const plus = 'plus';
}
