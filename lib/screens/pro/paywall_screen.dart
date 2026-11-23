import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../providers/app_settings.dart';
import '../../providers/pro_store.dart';
import '../../services/pro_backend.dart';
import '../../theme.dart';
import 'branding_screen.dart';

/// Opens a Pro feature: the Signature & Letterhead screen for Pro users,
/// the paywall for everyone else.
Future<void> openProFeature(BuildContext context) {
  final route = context.read<ProStore>().isPro
      ? MaterialPageRoute<void>(builder: (_) => const BrandingScreen())
      : MaterialPageRoute<void>(builder: (_) => const PaywallScreen(), fullscreenDialog: true);
  return Navigator.of(context).push(route);
}

/// "Letter Writer Pro": benefits, monthly / yearly plans, Subscribe, Restore.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _selectedId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await context.read<ProStore>().loadPlans();
    if (mounted) setState(() => _loading = false);
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _subscribe(ProPlan plan, AppStrings s) async {
    final outcome = await context.read<ProStore>().buy(plan);
    if (!mounted) return;
    switch (outcome) {
      case PurchaseOutcome.success:
        _toast(s.welcomePro);
        Navigator.of(context).pop();
      case PurchaseOutcome.failed:
        _toast(s.purchaseFailed);
      case PurchaseOutcome.cancelled:
        break;
    }
  }

  Future<void> _restore(AppStrings s) async {
    final pro = await context.read<ProStore>().restore();
    if (!mounted) return;
    _toast(pro ? s.restored : s.nothingToRestore);
    if (pro) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final store = context.watch<ProStore>();
    final plans = store.plans;
    final selected = plans.where((p) => p.id == _selectedId).firstOrNull ??
        plans.where((p) => p.isYearly).firstOrNull ??
        plans.firstOrNull;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _Header(strings: s),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    children: [
                      _Benefit(icon: Icons.draw, text: s.proBenefitSignature),
                      _Benefit(icon: Icons.badge, text: s.proBenefitLetterhead),
                      _Benefit(icon: Icons.block, text: s.proBenefitNoFooter),
                      _Benefit(icon: Icons.favorite, text: s.proBenefitSupport),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: _plansArea(s, store, plans, selected),
                ),
                if (kDebugMode)
                  Center(
                    child: TextButton(
                      onPressed: () => store.debugToggleUnlock(),
                      child: Text(
                        store.isPro ? 'Debug: lock Pro again' : 'Debug: unlock Pro for testing',
                        style: const TextStyle(fontFamily: latinFont, color: Colors.deepOrange),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: store.isPro || selected == null || store.busy ? null : () => _subscribe(selected, s),
                      child: store.busy
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                          : Text(store.isPro ? s.youArePro : s.subscribe),
                    ),
                  ),
                  TextButton(
                    onPressed: store.isAvailable && !store.busy ? () => _restore(s) : null,
                    child: Text(s.restore),
                  ),
                  Text(
                    s.renewNote,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _plansArea(AppStrings s, ProStore store, List<ProPlan> plans, ProPlan? selected) {
    if (!store.isAvailable) return _Message(text: s.proUnavailable);
    if (_loading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
    if (plans.isEmpty) {
      return Column(
        children: [
          _Message(text: s.plansLoadError),
          TextButton(onPressed: _load, child: Text(s.retry)),
        ],
      );
    }

    final monthly = plans.where((p) => !p.isYearly).firstOrNull;
    return Column(
      children: [
        for (final plan in plans)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PlanCard(
              title: plan.isYearly ? s.yearly : s.monthly,
              price: plan.priceString,
              period: plan.isYearly ? s.perYear : s.perMonth,
              badge: plan.isYearly && monthly != null && monthly.price > 0
                  ? s.savePercent(((1 - plan.price / (monthly.price * 12)) * 100).round())
                  : null,
              selected: plan.id == selected?.id,
              onTap: () => setState(() => _selectedId = plan.id),
            ),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [brandColor, brandColorDark]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 18),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: const Icon(Icons.workspace_premium, size: 36, color: Color(0xFFFFD54F)),
              ),
              const SizedBox(height: 8),
              Text(strings.pro, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 4),
              Text(
                strings.proTagline,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: brandColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: brandColor, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String period;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? brandColor.withValues(alpha: 0.06) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? brandColor : colors.outlineVariant, width: selected ? 2.5 : 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? brandColor : colors.outline),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wrap: the badge moves under the title if there isn't room.
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        if (badge != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(8)),
                            child: Text(badge!, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(period, style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF3F5FA), borderRadius: BorderRadius.circular(14)),
      child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
    );
  }
}
