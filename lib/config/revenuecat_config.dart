// RevenueCat settings for Letter Writer Pro.
//
// 1. In RevenueCat: Project settings → API keys → copy the Google Play key
//    (starts with "goog_") and paste it below.
// 2. Create an entitlement with the identifier below ("pro").
// 3. Create an offering (the "current"/default one) with a Monthly and an
//    Annual package, linked to your Google Play subscription products.
//
// While the key below still says REPLACE_ME, the app works normally but
// Pro cannot be bought (the Pro screen says "not available yet").
// It is a "public" key, so it is safe to keep in the app's code.

class RevenueCatConfig {
  static const googleApiKey = 'goog_AGEdwIRcyagKzzyKvvjLxlVeHRX';
  static const appleApiKey = 'appl_REPLACE_ME'; // For iOS later.

  /// The entitlement that unlocks Pro features.
  static const entitlementId = 'pro';

  static bool isConfigured(String key) => key.isNotEmpty && !key.contains('REPLACE_ME');
}
