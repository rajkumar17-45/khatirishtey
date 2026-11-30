// // import 'package:flutter/material.dart';
// //
// // import '../../../app/localization/localization_extension.dart';
// // import '../../../app/theme/app_colors.dart';
// // import '../../discovery/presentation/discovery_screen.dart';
// // import '../../interests/presentation/interests_screen.dart';
// // import '../../notifications/presentation/notifications_screen.dart';
// // import '../../profile/presentation/profile_screen.dart';
// //
// // class AppShell extends StatefulWidget {
// //   const AppShell({super.key});
// //
// //   @override
// //   State<AppShell> createState() => _AppShellState();
// // }
// //
// // class _AppShellState extends State<AppShell> {
// //   int _index = 0;
// //
// //   static const _titleKeys = ['discover', 'interests', 'updates', 'profile'];
// //   static const _pages = [
// //     DiscoveryScreen(),
// //     InterestsScreen(),
// //     NotificationsScreen(),
// //     ProfileScreen(),
// //   ];
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final scheme = Theme.of(context).colorScheme;
// //
// //     return Scaffold(
// //       extendBody: true,
// //       appBar: AppBar(
// //         toolbarHeight: 72,
// //         titleSpacing: 20,
// //         title: Row(
// //           children: [
// //             Container(
// //               width: 42,
// //               height: 42,
// //               decoration: BoxDecoration(
// //                 gradient: LinearGradient(
// //                   colors: [scheme.primary, scheme.primaryContainer],
// //                 ),
// //                 borderRadius: BorderRadius.circular(15),
// //                 boxShadow: [
// //                   BoxShadow(
// //                     color: scheme.primary.withValues(alpha: .18),
// //                     blurRadius: 16,
// //                     offset: const Offset(0, 6),
// //                   ),
// //                 ],
// //               ),
// //               child: const Icon(
// //                 Icons.auto_awesome_rounded,
// //                 color: AppColors.goldLight,
// //                 size: 21,
// //               ),
// //             ),
// //             const SizedBox(width: 11),
// //             Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   context.tr('app_name'),
// //                   style: const TextStyle(
// //                     fontSize: 17,
// //                     fontWeight: FontWeight.w800,
// //                     letterSpacing: -.35,
// //                   ),
// //                 ),
// //                 Text(
// //                   context.tr(_titleKeys[_index]),
// //                   style: TextStyle(
// //                     fontSize: 11,
// //                     letterSpacing: .65,
// //                     color: scheme.onSurfaceVariant,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ],
// //         ),
// //       ),
// //       body: Container(
// //         // decoration: BoxDecoration(
// //         //   gradient: LinearGradient(
// //         //     begin: Alignment.topLeft,
// //         //     end: Alignment.bottomRight,
// //         //     colors: [
// //         //       scheme.surface,
// //         //       scheme.primaryContainer.withValues(alpha: .10),
// //         //       scheme.secondaryContainer.withValues(alpha: .06),
// //         //     ],
// //         //     stops: const [0, .48, 1],
// //         //   ),
// //         // ),
// //         child: AnimatedSwitcher(
// //           duration: const Duration(milliseconds: 320),
// //           switchInCurve: Curves.easeOutCubic,
// //           switchOutCurve: Curves.easeInCubic,
// //           transitionBuilder: (child, animation) => FadeTransition(
// //             opacity: animation,
// //             child: SlideTransition(
// //               position: Tween<Offset>(
// //                 begin: const Offset(.018, 0),
// //                 end: Offset.zero,
// //               ).animate(animation),
// //               child: child,
// //             ),
// //           ),
// //           child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
// //         ),
// //       ),
// //       bottomNavigationBar: SafeArea(
// //         minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
// //         child: Container(
// //           height: 66,
// //           decoration: BoxDecoration(
// //             gradient: LinearGradient(
// //               begin: Alignment.topLeft,
// //               end: Alignment.bottomRight,
// //               colors: [
// //                 scheme.surface.withValues(alpha: .96),
// //                 scheme.primaryContainer.withValues(alpha: .48),
// //               ],
// //             ),
// //             borderRadius: BorderRadius.circular(22),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: scheme.primary.withValues(alpha: .16),
// //                 blurRadius: 28,
// //                 offset: const Offset(0, 10),
// //               ),
// //             ],
// //           ),
// //           child: NavigationBar(
// //             height: 66,
// //             backgroundColor: Colors.transparent,
// //             elevation: 0,
// //             labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
// //             selectedIndex: _index,
// //             onDestinationSelected: (value) => setState(() => _index = value),
// //             destinations: [
// //               NavigationDestination(
// //                 icon: const Icon(Icons.explore_outlined),
// //                 selectedIcon: const Icon(Icons.explore_rounded),
// //                 label: context.tr('discover'),
// //               ),
// //               NavigationDestination(
// //                 icon: const Icon(Icons.favorite_border_rounded),
// //                 selectedIcon: const Icon(Icons.favorite_rounded),
// //                 label: context.tr('interests'),
// //               ),
// //               NavigationDestination(
// //                 icon: const Icon(Icons.notifications_none_rounded),
// //                 selectedIcon: const Icon(Icons.notifications_rounded),
// //                 label: context.tr('updates'),
// //               ),
// //               NavigationDestination(
// //                 icon: const Icon(Icons.person_outline_rounded),
// //                 selectedIcon: const Icon(Icons.person_rounded),
// //                 label: context.tr('profile'),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../app/theme/app_colors.dart';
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
//   static const _titleKeys = ['discover', 'interests', 'updates', 'profile'];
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
//     final scheme = Theme.of(context).colorScheme;
//
//     return Scaffold(
//       extendBody: true,
//       appBar: AppBar(
//         toolbarHeight: 68,
//         titleSpacing: 20,
//         backgroundColor: Colors.transparent,
//         surfaceTintColor: Colors.transparent,
//         title: Row(
//           children: [
//             // Container(
//             //   width: 40,
//             //   height: 40,
//             //   decoration: BoxDecoration(
//             //     gradient: LinearGradient(
//             //       colors: [scheme.primary, scheme.primaryContainer],
//             //       begin: Alignment.topLeft,
//             //       end: Alignment.bottomRight,
//             //     ),
//             //     borderRadius: BorderRadius.circular(14),
//             //     boxShadow: [
//             //       BoxShadow(
//             //         color: scheme.primary.withValues(alpha: .22),
//             //         blurRadius: 14,
//             //         offset: const Offset(0, 5),
//             //       ),
//             //     ],
//             //   ),
//             //   child: const Icon(
//             //     Icons.auto_awesome_rounded,
//             //     color: AppColors.goldLight,
//             //     size: 20,
//             //   ),
//             // ),
//             // const SizedBox(width: 12),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   context.tr('app_name'),
//                   style: const TextStyle(
//                     fontSize: 17,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: -.35,
//                   ),
//                 ),
//                 AnimatedSwitcher(
//                   duration: const Duration(milliseconds: 200),
//                   child: Text(
//                     context.tr(_titleKeys[_index]),
//                     key: ValueKey(_index),
//                     style: TextStyle(
//                       fontSize: 11,
//                       letterSpacing: .6,
//                       color: scheme.onSurfaceVariant,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//       body: AnimatedSwitcher(
//         duration: const Duration(milliseconds: 280),
//         switchInCurve: Curves.easeOutCubic,
//         switchOutCurve: Curves.easeInCubic,
//         transitionBuilder: (child, animation) => FadeTransition(
//           opacity: animation,
//           child: SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(.02, 0),
//               end: Offset.zero,
//             ).animate(animation),
//             child: child,
//           ),
//         ),
//         child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
//       ),
//       bottomNavigationBar: SafeArea(
//         minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
//         child: Container(
//           height: 64,
//           padding: const EdgeInsets.symmetric(horizontal: 8),
//           decoration: BoxDecoration(
//             color: scheme.surface.withValues(alpha: .92),
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(
//               color: scheme.outlineVariant.withValues(alpha: .35),
//               width: .8,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: scheme.primary.withValues(alpha: .12),
//                 blurRadius: 24,
//                 offset: const Offset(0, 8),
//               ),
//             ],
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: List.generate(_navItems.length, (i) {
//               final item = _navItems[i];
//               final selected = _index == i;
//
//               return _NavButton(
//                 icon: selected ? item.active : item.icon,
//                 label: context.tr(item.key),
//                 selected: selected,
//                 onTap: () => setState(() => _index = i),
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _NavButton extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;
//
//   const _NavButton({
//     required this.icon,
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 220),
//         curve: Curves.easeOutCubic,
//         padding: EdgeInsets.symmetric(
//           horizontal: selected ? 16 : 12,
//           vertical: 8,
//         ),
//         decoration: BoxDecoration(
//           color: selected
//               ? scheme.primaryContainer.withValues(alpha: .55)
//               : Colors.transparent,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               icon,
//               size: 22,
//               color: selected ? scheme.primary : scheme.onSurfaceVariant,
//             ),
//             AnimatedSize(
//               duration: const Duration(milliseconds: 220),
//               curve: Curves.easeOutCubic,
//               child: selected
//                   ? Padding(
//                 padding: const EdgeInsets.only(left: 6),
//                 child: Text(
//                   label,
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: scheme.primary,
//                   ),
//                 ),
//               )
//                   : const SizedBox.shrink(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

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

  static const _titleKeys = ['discover', 'interests', 'updates', 'profile'];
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
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        toolbarHeight: 60,
        titleSpacing: 20,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Text(
          context.tr('app_name'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -.4,
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: _RibbonNav(
          index: _index,
          items: _navItems
              .map((e) => (e.icon, e.active, context.tr(e.key)))
              .toList(),
          onChanged: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Ribbon nav — label ribbon slides above the icon strip             */
/* ================================================================== */

class _RibbonNav extends StatelessWidget {
  const _RibbonNav({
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final tabWidth = width / items.length;

        return SizedBox(
          // height: 96, // ribbon (28) + gap (4) + icons (64)
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Ribbon + notch, slides horizontally ──────────
              // AnimatedPositioned(
              //   duration: const Duration(milliseconds: 320),
              //   curve: Curves.easeOutCubic,
              //   left: (tabWidth * index) + (tabWidth / 2) - 52,
              //   top: 0,
              //   child: Column(
              //     children: [
              //       Container(
              //         width: 104,
              //         height: 28,
              //         decoration: BoxDecoration(
              //           color: scheme.primary,
              //           borderRadius: BorderRadius.circular(14),
              //         ),
              //         alignment: Alignment.center,
              //         child: AnimatedSwitcher(
              //           duration: const Duration(milliseconds: 220),
              //           transitionBuilder: (child, anim) => FadeTransition(
              //             opacity: anim,
              //             child: SlideTransition(
              //               position: Tween<Offset>(
              //                 begin: const Offset(.15, 0),
              //                 end: Offset.zero,
              //               ).animate(anim),
              //               child: child,
              //             ),
              //           ),
              //           child: Text(
              //             items[index].$3,
              //             key: ValueKey('ribbon-$index'),
              //             maxLines: 1,
              //             overflow: TextOverflow.ellipsis,
              //             style: TextStyle(
              //               fontSize: 11,
              //               fontWeight: FontWeight.w800,
              //               letterSpacing: .4,
              //               color: scheme.onPrimary,
              //             ),
              //           ),
              //         ),
              //       ),
              //       // Downward arrow
              //       // CustomPaint(
              //       //   size: const Size(14, 7),
              //       //   painter: _NotchPainter(color: scheme.primary),
              //       // ),
              //     ],
              //   ),
              // ),

              // ── Icon strip, always visible ───────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: .5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: List.generate(items.length, (i) {
                      final (outline, filled, _) = items[i];
                      final selected = i == index;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onChanged(i),
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: selected
                                    ? scheme.primaryContainer
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: AnimatedSwitcher(
                                duration:
                                const Duration(milliseconds: 220),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(
                                      scale: anim,
                                      child: child,
                                    ),
                                child: Icon(
                                  selected ? filled : outline,
                                  key: ValueKey('$i-$selected'),
                                  size: 22,
                                  color: selected
                                      ? scheme.onPrimaryContainer
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/* ================================================================== */
/*  Notch painter — small triangle pointing down from the ribbon      */
/* ================================================================== */

class _NotchPainter extends CustomPainter {
  const _NotchPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NotchPainter oldDelegate) =>
      oldDelegate.color != color;
}