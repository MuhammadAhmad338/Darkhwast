import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/pro_backend.dart';

/// Knows whether the user has Letter Writer Pro, and handles buying/restoring.
class ProStore extends ChangeNotifier {
  ProStore(this._backend, this._prefs) : _isPro = _prefs.getBool(_cacheKey) ?? false;

  final ProBackend _backend;
  final SharedPreferences _prefs;

  // Remembered on the phone so Pro still works offline right after start-up.
  static const _cacheKey = 'pro_cached';

  bool _isPro;
  bool _debugUnlocked = false;
  List<ProPlan> _plans = const [];
  bool _busy = false;

  bool get isPro => _isPro || _debugUnlocked;
  bool get isAvailable => _backend.isAvailable;
  List<ProPlan> get plans => _plans;
  bool get busy => _busy;

  Future<void> init() async {
    try {
      await _backend.init();
      _backend.onProChanged(_setPro);
      await _setPro(await _backend.isPro());
    } catch (e) {
      debugPrint('Pro: could not check status ($e). Using saved status.');
    }
  }

  /// Loads the prices for the Pro screen.
  Future<void> loadPlans() async {
    if (_plans.isNotEmpty) return;
    try {
      _plans = await _backend.plans();
    } catch (e) {
      debugPrint('Pro: could not load plans ($e)');
    }
    notifyListeners();
  }

  Future<PurchaseOutcome> buy(ProPlan plan) async {
    _setBusy(true);
    try {
      final outcome = await _backend.buy(plan);
      if (outcome == PurchaseOutcome.success) await _setPro(true);
      return outcome;
    } catch (e) {
      debugPrint('Pro: purchase failed ($e)');
      return PurchaseOutcome.failed;
    } finally {
      _setBusy(false);
    }
  }

  /// "Restore purchases": for a new phone or after reinstalling.
  Future<bool> restore() async {
    _setBusy(true);
    try {
      final pro = await _backend.restore();
      await _setPro(pro);
      return pro;
    } catch (e) {
      debugPrint('Pro: restore failed ($e)');
      return false;
    } finally {
      _setBusy(false);
    }
  }

  /// Debug builds only: try Pro features without paying.
  void debugToggleUnlock() {
    if (!kDebugMode) return;
    _debugUnlocked = !_debugUnlocked;
    notifyListeners();
  }

  Future<void> _setPro(bool value) async {
    _isPro = value;
    await _prefs.setBool(_cacheKey, value);
    notifyListeners();
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }
}
