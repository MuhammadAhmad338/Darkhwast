import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/app_settings.dart';
import 'get_started_screen.dart';
import 'overview_screen.dart';

/// First launch only: Get Started → Overview → (home screen).
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  bool _showOverview = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Android back button on the overview goes back to Get Started.
      canPop: !_showOverview,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showOverview = false);
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showOverview
            ? OverviewScreen(
                key: const ValueKey('overview'),
                onBack: () => setState(() => _showOverview = false),
                // The app switches to the home screen when this is saved.
                onFinish: () => context.read<AppSettings>().finishOnboarding(),
              )
            : GetStartedScreen(
                key: const ValueKey('getStarted'),
                onGetStarted: () => setState(() => _showOverview = true),
              ),
      ),
    );
  }
}
