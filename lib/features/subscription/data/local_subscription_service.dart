import 'package:docuscan/features/subscription/domain/subscription_plan.dart';
import 'package:docuscan/features/subscription/domain/subscription_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalSubscriptionService implements SubscriptionService {
  static const _free = SubscriptionSnapshot(
    tierId: SubscriptionTiers.free,
    entitlements: {
      Entitlement.coreScanning,
      Entitlement.corePdf,
      Entitlement.coreEditing,
      Entitlement.coreOcr,
      Entitlement.localStorage,
      Entitlement.basicOrganization,
    },
  );

  @override
  SubscriptionSnapshot current() => _free;

  @override
  Stream<SubscriptionSnapshot> watch() =>
      Stream<SubscriptionSnapshot>.value(_free);

  @override
  Future<void> refresh() async {}
}

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  return LocalSubscriptionService();
});

final subscriptionSnapshotProvider = Provider<SubscriptionSnapshot>((ref) {
  return ref.watch(subscriptionServiceProvider).current();
});
