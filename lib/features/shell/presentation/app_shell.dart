import 'package:flutter/material.dart';

import '../../../app/config/app_config.dart';
import '../../../app/localization/localization_extension.dart';
import '../../discovery/presentation/discovery_screen.dart';
import '../../interests/presentation/interests_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = [
    DiscoveryScreen(),
    InterestsScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  static const _navItems = [
    (icon: Icons.explore_outlined, active: Icons.explore_rounded, key: 'discover'),
    (icon: Icons.favorite_border_rounded, active: Icons.favorite_rounded, key: 'interests'),
    (icon: Icons.notifications_none_rounded, active: Icons.notifications_rounded, key: 'updates'),
    (icon: Icons.person_outline_rounded, active: Icons.person_rounded, key: 'profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        toolbarHeight: 66,
        titleSpacing: 20,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'K',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Text(
              context.tr('app_name'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -.35,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (AppConfig.useStaticData)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: Text(
                context.tr('static_data_mode_banner'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onTertiaryContainer,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, .012),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: _LuxuryNavigationBar(
          index: _index,
          items: _navItems
              .map((item) => (item.icon, item.active, context.tr(item.key)))
              .toList(),
          onChanged: (index) => setState(() => _index = index),
        ),
      ),
    );
  }
}

class _LuxuryNavigationBar extends StatelessWidget {
  const _LuxuryNavigationBar({
    required this.index,
    required this.items,
    required this.onChanged,
  });

  final int index;
  final List<(IconData, IconData, String)> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 72,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: isDark ? .98 : .97),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: .45),
          width: .8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? .24 : .075),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (itemIndex) {
          final (outlineIcon, activeIcon, label) = items[itemIndex];
          final selected = itemIndex == index;

          return Expanded(
            child: Semantics(
              button: true,
              selected: selected,
              label: label,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () => onChanged(itemIndex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primaryContainer.withValues(alpha: .9)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: Center(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: selected
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    activeIcon,
                                    size: 19,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: scheme.onPrimaryContainer,
                                      fontSize: 10,
                                      height: 1,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -.1,
                                    ),
                                  ),
                                ],
                              )
                            : Icon(
                                outlineIcon,
                                size: 22,
                                color: scheme.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
