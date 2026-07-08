import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../state/providers.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'info_screen.dart';

/// 하단 탭 (홈/히스토리/정보)
class TabsScaffold extends ConsumerWidget {
  const TabsScaffold({super.key});
  static const _pages = [HomeScreen(), HistoryScreen(), InfoScreen()];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final index = ref.watch(tabIndexProvider);
    return Scaffold(
      backgroundColor: c.bg,
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: c.card,
          indicatorColor: c.primaryFaint,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        child: NavigationBar(
          selectedIndex: index,
          height: 64,
          onDestinationSelected: (i) => ref.read(tabIndexProvider.notifier).state = i,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '홈'),
            NavigationDestination(icon: Icon(Icons.access_time), selectedIcon: Icon(Icons.access_time_filled), label: '히스토리'),
            NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info), label: '정보'),
          ],
        ),
      ),
    );
  }
}
