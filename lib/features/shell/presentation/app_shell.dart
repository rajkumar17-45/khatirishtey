// import 'package:flutter/material.dart';
//
// import '../../../app/config/app_config.dart';
// import '../../../app/localization/localization_extension.dart';
// import '../../discovery/presentation/discovery_screen.dart';
// import '../../interests/presentation/interests_screen.dart';
// import '../../notifications/presentation/notifications_screen.dart';
// import '../../profile/presentation/profile_screen.dart';
//
// class AppShell extends StatefulWidget {
//   const AppShell({super.key});
//
//   @override
//   State<AppShell> createState() => _AppShellState();
// }
//
// class _AppShellState extends State<AppShell> {
//   int _index = 0;
//
//   static const _pages = [
//     DiscoveryScreen(),
//     InterestsScreen(),
//     NotificationsScreen(),
//     ProfileScreen(),
//   ];
//
//   static const _navItems = [
//     (icon: Icons.explore_outlined, active: Icons.explore_rounded, key: 'discover'),
//     (icon: Icons.favorite_border_rounded, active: Icons.favorite_rounded, key: 'interests'),
//     (icon: Icons.notifications_none_rounded, active: Icons.notifications_rounded, key: 'updates'),
//     (icon: Icons.person_outline_rounded, active: Icons.person_rounded, key: 'profile'),
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBody: true,
//       appBar: AppBar(
//         toolbarHeight: 66,
//         titleSpacing: 20,
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         surfaceTintColor: Colors.transparent,
//         title: Row(
//           children: [
//             Container(
//               width: 36,
//               height: 36,
//               decoration: BoxDecoration(
//                 color: Theme.of(context).colorScheme.primaryContainer,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               alignment: Alignment.center,
//               child: Text(
//                 'K',
//                 style: TextStyle(
//                   color: Theme.of(context).colorScheme.onPrimaryContainer,
//                   fontSize: 21,
//                   fontWeight: FontWeight.w900,
//                   letterSpacing: -1,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 11),
//             Text(
//               context.tr('app_name'),
//               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: -.35,
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           if (AppConfig.useStaticData)
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
//               color: Theme.of(context).colorScheme.tertiaryContainer,
//               child: Text(
//                 context.tr('static_data_mode_banner'),
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: Theme.of(context).colorScheme.onTertiaryContainer,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           Expanded(
//             child: AnimatedSwitcher(
//               duration: const Duration(milliseconds: 320),
//               switchInCurve: Curves.easeOutCubic,
//               switchOutCurve: Curves.easeInCubic,
//               transitionBuilder: (child, animation) => FadeTransition(
//                 opacity: animation,
//                 child: SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(0, .012),
//                     end: Offset.zero,
//                   ).animate(animation),
//                   child: child,
//                 ),
//               ),
//               child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: SafeArea(
//         top: false,
//         minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
//         child: _LuxuryNavigationBar(
//           index: _index,
//           items: _navItems
//               .map((item) => (item.icon, item.active, context.tr(item.key)))
//               .toList(),
//           onChanged: (index) => setState(() => _index = index),
//         ),
//       ),
//     );
//   }
// }
//
// class _LuxuryNavigationBar extends StatelessWidget {
//   const _LuxuryNavigationBar({
//     required this.index,
//     required this.items,
//     required this.onChanged,
//   });
//
//   final int index;
//   final List<(IconData, IconData, String)> items;
//   final ValueChanged<int> onChanged;
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//
//     return Container(
//       height: 72,
//       padding: const EdgeInsets.all(6),
//       decoration: BoxDecoration(
//         color: scheme.surface.withValues(alpha: isDark ? .98 : .97),
//         borderRadius: BorderRadius.circular(25),
//         border: Border.all(
//           color: scheme.outlineVariant.withValues(alpha: .45),
//           width: .8,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: isDark ? .24 : .075),
//             blurRadius: 28,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Row(
//         children: List.generate(items.length, (itemIndex) {
//           final (outlineIcon, activeIcon, label) = items[itemIndex];
//           final selected = itemIndex == index;
//
//           return Expanded(
//             child: Semantics(
//               button: true,
//               selected: selected,
//               label: label,
//               child: Material(
//                 color: Colors.transparent,
//                 child: InkWell(
//                   borderRadius: BorderRadius.circular(19),
//                   onTap: () => onChanged(itemIndex),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 260),
//                     curve: Curves.easeOutCubic,
//                     margin: const EdgeInsets.symmetric(horizontal: 2),
//                     decoration: BoxDecoration(
//                       color: selected
//                           ? scheme.primaryContainer.withValues(alpha: .9)
//                           : Colors.transparent,
//                       borderRadius: BorderRadius.circular(19),
//                     ),
//                     child: Center(
//                       child: AnimatedSize(
//                         duration: const Duration(milliseconds: 220),
//                         curve: Curves.easeOutCubic,
//                         child: selected
//                             ? Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Icon(
//                                     activeIcon,
//                                     size: 19,
//                                     color: scheme.onPrimaryContainer,
//                                   ),
//                                   const SizedBox(height: 3),
//                                   Text(
//                                     label,
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: TextStyle(
//                                       color: scheme.onPrimaryContainer,
//                                       fontSize: 10,
//                                       height: 1,
//                                       fontWeight: FontWeight.w800,
//                                       letterSpacing: -.1,
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : Icon(
//                                 outlineIcon,
//                                 size: 22,
//                                 color: scheme.onSurfaceVariant,
//                               ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }
// }
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/config/app_config.dart';
import '../../../app/localization/localization_extension.dart';
import '../../discovery/presentation/discovery_screen.dart';
import '../../interests/presentation/interests_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/profile_screen.dart';

typedef _NavTabSpec = ({IconData outline, IconData active, String label});

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = <Widget>[
    DiscoveryScreen(),
    InterestsScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  static const _navSpecs = <({IconData icon, IconData active, String key})>[
    (
    icon: Icons.explore_outlined,
    active: Icons.explore_rounded,
    key: 'discover',
    ),
    (
    icon: Icons.favorite_border_rounded,
    active: Icons.favorite_rounded,
    key: 'interests',
    ),
    (
    icon: Icons.notifications_none_rounded,
    active: Icons.notifications_rounded,
    key: 'updates',
    ),
    (
    icon: Icons.person_outline_rounded,
    active: Icons.person_rounded,
    key: 'profile',
    ),
  ];

  void _selectTab(int next) {
    if (next == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final resolvedTabs = _navSpecs
        .map<
        _NavTabSpec
    >((item) => (outline: item.icon, active: item.active, label: context.tr(item.key)))
        .toList();

    return Scaffold(
      extendBody: true,
      backgroundColor: colors.surface,
      appBar: AppBar(
        toolbarHeight: 62,
        titleSpacing: 20,
        backgroundColor: colors.surface.withValues(alpha: 0.92),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            // Tactile Brand Monogram Emblem
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary,
                    Color.lerp(colors.primary, colors.tertiary, 0.32) ??
                        colors.primary,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'K',
                style: TextStyle(
                  color: colors.onPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                context.tr('app_name'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            // Animated Active Section Indicator Pill
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              child: Container(
                key: ValueKey(_index),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      resolvedTabs[_index].label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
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
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              color: colors.tertiaryContainer,
              child: Text(
                context.tr('static_data_mode_banner'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onTertiaryContainer,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: List.generate(_pages.length, (i) {
                final active = i == _index;
                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  opacity: active ? 1.0 : 0.0,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    scale: active ? 1.0 : 0.985,
                    child: _pages[i],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: _FloatingGlassCapsuleDock(
          index: _index,
          tabs: resolvedTabs,
          onChanged: _selectTab,
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Floating Glass Capsule Dock with Sliding Pill Indicator           */
/* ================================================================== */

class _FloatingGlassCapsuleDock extends StatelessWidget {
  const _FloatingGlassCapsuleDock({
    required this.index,
    required this.tabs,
    required this.onChanged,
  });

  final int index;
  final List<_NavTabSpec> tabs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final count = tabs.length;

    // Map index 0..count-1 to Alignment(-1.0 .. +1.0)
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * index / (count - 1));

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 70,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: isDark ? 0.84 : 0.88),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.4),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.09),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Spring-Physics Sliding Active Capsule
              AnimatedAlign(
                alignment: Alignment(alignX, 0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.32),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Interactive Tab Targets
              Row(
                children: List.generate(count, (i) {
                  final tab = tabs[i];
                  final selected = i == index;

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: tab.label,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(i),
                        child: Center(
                          child: AnimatedScale(
                            scale: selected ? 1.0 : 0.94,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  selected ? tab.active : tab.outline,
                                  size: selected ? 20 : 22,
                                  color: selected
                                      ? colors.onPrimary
                                      : colors.onSurfaceVariant,
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  child: selected
                                      ? Padding(
                                    padding: const EdgeInsets.only(
                                      top: 3,
                                    ),
                                    child: Text(
                                      tab.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: colors.onPrimary,
                                        fontSize: 10,
                                        height: 1.05,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.1,
                                      ),
                                    ),
                                  )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}