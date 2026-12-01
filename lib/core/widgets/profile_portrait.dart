import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/localization/localization_extension.dart';

/// Remote editorial portraits for the demo profiles.
/// These are illustrative, never treated as a member's verified photo.
class ProfilePortrait extends StatelessWidget {
  const ProfilePortrait({
    super.key,
    required this.profileId,
    required this.name,
    required this.gender,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });

  final String profileId;
  final String name;
  final String gender;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  /* ----------------------------------------------------------------
     Curated portrait pools — more images = more variety.
     ---------------------------------------------------------------- */
  static const _malePortraits = [
    'photo-1507003211169-0a1dd7228f2d',
    'photo-1500648767791-00dcc994a43e',
    'photo-1506794778202-cad84cf45f1d',
    'photo-1531427186611-ecfd6d936c79',
    'photo-1560250097-0b93528c311a',
    'photo-1492562080023-ab3db95bfbce',
    'photo-1519085360753-af0119f7cbe7',
    'photo-1557862921-37829c790f19',
  ];

  static const List<String> _femalePortraits = [
    // Modern female portraits
    'photo-1494790108377-be9c29b29330',
    'photo-1438761681033-6461ffad8d80',
    'photo-1544005313-94ddf0286df2',

    // Indian traditional saree portraits
    'photo-1610030469983-98e550d6193c',
    'photo-1617627143750-d86bc21e42bb',
    'photo-1583391733956-6c78276477e8',
  ];
  String get _imageUrl {
    final g = gender.toLowerCase();
    final isFemale = g == 'female' || g == 'f' || g == 'girl' || g == 'woman';
    final portraits = isFemale
        ? _femalePortraits
        : (g == 'male' || g == 'm' || g == 'boy' || g == 'man')
        ? _malePortraits
        : _femalePortraits; // safe default for demo

    if (portraits.isEmpty) return '';

    // Deterministic index from profileId so the same card always
    // shows the same portrait across app restarts.
    final hash = profileId.codeUnits.fold<int>(
      0,
          (sum, unit) => (sum * 31 + unit) & 0x7fffffff,
    );
    final photo = portraits[hash % portraits.length];

    // No fit=crop → keeps natural aspect ratio for full-screen viewing.
    // w=800 + q=85 is a good balance for thumbnails and hero.
    return 'https://images.unsplash.com/$photo?auto=format&w=800&q=85';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = name.trim().isEmpty
        ? '?'
        : name.trim().substring(0, 1).toUpperCase();

    return Semantics(
      image: true,
      label: context.tr(
        'representative_photo_for_profile',
        params: {'name': name},
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: _imageUrl.isEmpty
              ? _PortraitPlaceholder(initials: initials, colors: colors)
              : CachedNetworkImage(
            imageUrl: _imageUrl,
            fit: fit,
            width: width,
            height: height,
            fadeInDuration: const Duration(milliseconds: 200),
            // Decode at roughly the requested size for memory efficiency.
            memCacheWidth: width?.isFinite == true
                ? (width! * 2).round()
                : 800,
            placeholder: (context, _) => _PortraitPlaceholder(
              initials: initials,
              colors: colors,
            ),
            errorWidget: (context, _, _) => _PortraitPlaceholder(
              initials: initials,
              colors: colors,
            ),
          ),
        ),
      ),
    );
  }
}

class _PortraitPlaceholder extends StatelessWidget {
  const _PortraitPlaceholder({required this.initials, required this.colors});

  final String initials;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          colors.primaryContainer,
          colors.primary.withValues(alpha: .35),
        ],
      ),
    ),
    child: Center(
      child: Text(
        initials,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}