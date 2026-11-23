import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/revenuecat_config.dart';

/// A subscription plan shown on the Pro screen.
class ProPlan {
  const ProPlan({
    required this.id,
    required this.isYearly,
    required this.priceString,
    required this.price,
    this.package,
  });

  final String id;
  final bool isYearly;

  /// Price as the store shows it, in the buyer's own currency, e.g. "\$4.99" or "Rs 250.00".
  final String priceString;
  final double price;

  /// The RevenueCat package (null in tests / the fake backend).
  final Package? package;
}

enum PurchaseOutcome { success, cancelled, failed }

/// Everything the app needs from the payment system. The real one uses
/// RevenueCat; tests and "not configured yet" use the others below.
abstract class ProBackend {
  /// False when no RevenueCat key has been set yet.
  bool get isAvailable;

  Future<void> init();
  Future<bool> isPro();
  Future<List<ProPlan>> plans();
  Future<PurchaseOutcome> buy(ProPlan plan);
  Future<bool> restore();

  /// Called when Pro turns on/off outside the app (renewal, cancellation).
  void onProChanged(void Function(bool isPro) listener);

  /// Picks the right backend for this phone.
  static ProBackend create() {
    final key = !kIsWeb && Platform.isIOS ? RevenueCatConfig.appleApiKey : RevenueCatConfig.googleApiKey;
    return RevenueCatConfig.isConfigured(key) ? RevenueCatBackend(key) : UnavailableBackend();
  }
}

/// Real payments through RevenueCat (Google Play / App Store).
class RevenueCatBackend implements ProBackend {
  RevenueCatBackend(this.apiKey);

  final String apiKey;

  @override
  bool get isAvailable => true;

  static bool _hasPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(RevenueCatConfig.entitlementId);

  @override
  Future<void> init() async {
    if (kDebugMode) await Purchases.setLogLevel(LogLevel.debug);
    await Purchases.configure(PurchasesConfiguration(apiKey));
  }

  @override
  Future<bool> isPro() async => _hasPro(await Purchases.getCustomerInfo());

  @override
  Future<List<ProPlan>> plans() async {
    final offering = (await Purchases.getOfferings()).current;
    if (offering == null) return const [];
    return [
      for (final p in [offering.monthly, offering.annual])
        if (p != null)
          ProPlan(
            id: p.identifier,
            isYearly: p.packageType == PackageType.annual,
            priceString: p.storeProduct.priceString,
            price: p.storeProduct.price,
            package: p,
          ),
    ];
  }

  @override
  Future<PurchaseOutcome> buy(ProPlan plan) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(plan.package!));
      return _hasPro(result.customerInfo) ? PurchaseOutcome.success : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      return code == PurchasesErrorCode.purchaseCancelledError ? PurchaseOutcome.cancelled : PurchaseOutcome.failed;
    }
  }

  @override
  Future<bool> restore() async => _hasPro(await Purchases.restorePurchases());

  @override
  void onProChanged(void Function(bool isPro) listener) {
    Purchases.addCustomerInfoUpdateListener((info) => listener(_hasPro(info)));
  }
}

/// Used until a RevenueCat key is added: nothing can be bought.
class UnavailableBackend implements ProBackend {
  @override
  bool get isAvailable => false;
  @override
  Future<void> init() async {}
  @override
  Future<bool> isPro() async => false;
  @override
  Future<List<ProPlan>> plans() async => const [];
  @override
  Future<PurchaseOutcome> buy(ProPlan plan) async => PurchaseOutcome.failed;
  @override
  Future<bool> restore() async => false;
  @override
  void onProChanged(void Function(bool isPro) listener) {}
}

/// Pretend payments, for automated tests.
class FakeProBackend implements ProBackend {
  FakeProBackend({this.pro = false, this.outcome = PurchaseOutcome.success});

  bool pro;
  PurchaseOutcome outcome;

  @override
  bool get isAvailable => true;
  @override
  Future<void> init() async {}
  @override
  Future<bool> isPro() async => pro;
  @override
  Future<List<ProPlan>> plans() async => const [
        ProPlan(id: 'monthly', isYearly: false, priceString: '\$4.99', price: 4.99),
        ProPlan(id: 'yearly', isYearly: true, priceString: '\$29.99', price: 29.99),
      ];
  @override
  Future<PurchaseOutcome> buy(ProPlan plan) async {
    if (outcome == PurchaseOutcome.success) pro = true;
    return outcome;
  }

  @override
  Future<bool> restore() async => pro;
  @override
  void onProChanged(void Function(bool isPro) listener) {}
}
