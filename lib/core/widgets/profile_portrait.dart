import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/localization/localization_extension.dart';

/// Remote editorial portraits for the demo profiles. These are illustrative,
/// never treated as a member's verified photo; production member photos should
/// come from the profile's own photo URL.
class ProfilePortrait extends StatelessWidget {
  const ProfilePortrait({
    super.key,
    required this.profileId,
    required this.name,
    required this.gender,
    required this.width,
    required this.height,
    this.borderRadius = 16,
  });

  final String profileId;
  final String name;
  final String gender;
  final double width;
  final double height;
  final double borderRadius;

  static const _malePortraits = [
    'photo-1756734004064-3c796a9939ca',
    'photo-1724857457968-351e2e4b252a',
    'photo-1760110885990-11520997b2f4',
  ];
  static const _femalePortraits = [
    'photo-1778148046511-27141f5f01ae',
    'photo-1747205947026-8b2a290ccc97',
    'photo-1693382505795-3285ef9370be',
  ];

  String get _imageUrl {
    final portraits = switch (gender.toLowerCase()) {
      'male' => _malePortraits,
      'female' => _femalePortraits,
      _ => const <String>[],
    };
    if (portraits.isEmpty) return '';
    final index = switch (profileId) {
      'C-48291' => 0,
      'C-71520' => 1,
      'E-13984' => 2,
      _ => profileId.codeUnits.fold<int>(
        0,
        (sum, unit) => (sum * 31 + unit) & 0x7fffffff,
      ),
    };
    final photo = portraits[index % portraits.length];
    return 'https://images.unsplash.com/$photo?auto=format&fit=crop&crop=faces&w=800&q=85';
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
                  fit: BoxFit.cover,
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
  Widget build(BuildContext context) => ColoredBox(
    color: colors.primaryContainer,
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
