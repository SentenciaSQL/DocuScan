import 'package:docuscan/features/subscription/domain/subscription_plan.dart';

/// Abstraction for a future RevenueCat-backed subscription.
///
/// Phase 1 ships a local free snapshot and does not restrict core features.
abstract class SubscriptionService {
  Stream<SubscriptionSnapshot> watch();
  SubscriptionSnapshot current();
  Future<void> refresh();
}
