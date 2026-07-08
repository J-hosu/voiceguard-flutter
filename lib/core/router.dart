import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../screens/onboarding_screen.dart';
import '../screens/prevention_screen.dart';
import '../screens/realtime_screen.dart';
import '../screens/result_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tabs_scaffold.dart';
import '../screens/upload_screen.dart';
import '../screens/warning_screen.dart';
import '../state/providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<bool?>(ref.read(appProvider));
  ref.listen(appProvider, (_, n) => refresh.value = n);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final onboarded = ref.read(appProvider);
      final loc = state.matchedLocation;
      if (onboarded == null) return loc == '/' ? null : '/';
      if (!onboarded) return loc == '/onboarding' ? null : '/onboarding';
      if (loc == '/' || loc == '/onboarding') return '/tabs';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const _Splash()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/tabs', builder: (_, __) => const TabsScaffold()),
      GoRoute(path: '/upload', builder: (_, __) => const UploadScreen()),
      GoRoute(
        path: '/realtime',
        builder: (_, s) => RealtimeScreen(scenarioId: s.uri.queryParameters['scenario']),
      ),
      GoRoute(
        path: '/warning',
        builder: (_, s) {
          final q = s.uri.queryParameters;
          return WarningScreen(
            score: double.tryParse(q['score'] ?? '') ?? 0.88,
            patterns: (q['patterns'] ?? '').split('|').where((e) => e.isNotEmpty).toList(),
            category: q['category'] ?? '',
          );
        },
      ),
      GoRoute(
        path: '/result',
        builder: (_, s) => ResultScreen(id: int.tryParse(s.uri.queryParameters['id'] ?? '') ?? 0),
      ),
      GoRoute(path: '/prevention', builder: (_, __) => const PreventionScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
});

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
