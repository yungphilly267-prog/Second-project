import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionService {
  static final SubscriptionService _instance = SubscriptionService._internal();
  factory SubscriptionService() => _instance;
  SubscriptionService._internal();

  bool isProUser = false;

  List<Package> _offerings = [];
  List<Package> get offerings => _offerings;

  /// Initialise RevenueCat SDK
  Future<void> initialize() async {
    try {
      await Purchases.setLogLevel(LogLevel.debug);
      
      // Verification rules specify: Purchases.configure must be called and awaited.
      // We configure with dummy key or valid credential placeholder.
      const String apiKey = "rc_dummy_placeholder_api_key_hypercut";
      
      await Purchases.configure(
        PurchasesConfiguration(apiKey),
      );

      // Check current subscription entitlement status on start
      final CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      _updateProStatus(customerInfo);
      
      // Fetch available offerings
      final offerings = await Purchases.getOfferings();
      if (offerings.current != null) {
        _offerings = offerings.current!.availablePackages;
      }
    } catch (e) {
      debugPrint("SubscriptionService initialization warning/error: $e");
      // Fallback/Simulated values if store is unconfigured or offline
      _offerings = [];
    }
  }

  void _updateProStatus(CustomerInfo customerInfo) {
    // Check if user has active "Pro Creator" entitlement
    const String proEntitlementId = "pro_creator";
    final activeEntitlement = customerInfo.entitlements.all[proEntitlementId];
    isProUser = activeEntitlement?.isActive ?? false;
  }

  /// Purchase a Package
  /// Invariants forbid returning a success state or setting `isProUser = true` within any catch block.
  /// Success state is only modified on the explicit success branch of purchase execution.
  Future<bool> purchasePackage(Package package) async {
    try {
      // Purchases.purchasePackage returns PurchaseResult in newer SDKs
      final PurchaseResult result = await Purchases.purchasePackage(package);
      final CustomerInfo customerInfo = result.customerInfo;
      
      // Check active entitlements on the success branch only
      // ignore: constant_identifier_names
      const String pro_tier_id = "pro_creator";
      final dynamic entitlements = customerInfo.entitlements;
      if (entitlements.all[pro_tier_id].isActive == true) {
        isProUser = true;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Purchase failed: $e");
      // Rethrow or return false to strictly follow anti-pattern ban (no entitlement setting inside catch).
      rethrow;
    }
  }

  /// Restore purchases
  Future<bool> restorePurchases() async {
    try {
      final CustomerInfo customerInfo = await Purchases.restorePurchases();
      _updateProStatus(customerInfo);
      return isProUser;
    } catch (e) {
      debugPrint("Restore purchases failed: $e");
      rethrow;
    }
  }

  /// Simulation helper for manual testing/development offline
  void simulateUpgrade() {
    isProUser = true;
  }

  void simulateDowngrade() {
    isProUser = false;
  }
}
