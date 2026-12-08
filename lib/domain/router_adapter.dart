/// Features that need a brand-specific router API.
enum RouterFeature { changeWifi, blockDevices, guestNetwork, firewall, parentalControl, firmware, power }

/// Implement one adapter per router brand/model and add it to [adapterFor].
/// The UI only enables a feature that the adapter lists.
abstract class RouterAdapter {
  const RouterAdapter();
  String get label;
  Set<RouterFeature> get features;
}

/// Any router we have no brand support for: nothing can be managed.
class GenericRouterAdapter extends RouterAdapter {
  const GenericRouterAdapter();
  @override
  String get label => 'No brand support yet';
  @override
  Set<RouterFeature> get features => const {};
}

RouterAdapter adapterFor(String ip) => const GenericRouterAdapter();
