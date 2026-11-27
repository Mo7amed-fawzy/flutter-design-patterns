import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes.dart';
import '../../../../widgets/platform_specific/platform_back_button.dart';
import '../../../constants/constants.dart';
import '../../../data/models/design_pattern.dart';
import '../../../helpers/helpers.dart';
import '../../../widgets/logo_button.dart';

class DetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DetailsAppBar({required this.designPattern}) : compact = false;

  const DetailsAppBar.compact({required this.designPattern}) : compact = true;

  final DesignPattern designPattern;
  final bool compact;

  void _openArticle() {
    unawaited(UrlLauncher.launchUrl(designPattern.articleUrl));
  }

  @override
  Widget build(BuildContext context) {
    const color = appForeground;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: appSurface,
      leading: kIsWeb
          ? IconButton(
              tooltip: 'الرجوع للرئيسية',
              icon: const Icon(Icons.arrow_forward),
              onPressed: () => context.go('/'),
            )
          : const PlatformBackButton(color: color),
      title: compact
          ? Text(
              designPattern.title,
              style: const TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w700, color: color),
              overflow: TextOverflow.ellipsis,
            )
          : Row(
              children: [
                TextButton(onPressed: () => context.go('/'), child: const Text('الرئيسية')),
                const Icon(Icons.chevron_left, size: 18, color: appMutedForeground),
                Expanded(
                  child: Text(
                    designPattern.title,
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: LayoutConstants.paddingM),
          child: !compact
              ? TextButton.icon(
                  onPressed: _openArticle,
                  icon: Image.asset('assets/images/logo.png', width: 24.0),
                  label: Row(
                    children: [
                      Text('اقرأ المقال', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color)),
                      const SizedBox(width: LayoutConstants.spaceM),
                      const Icon(Icons.open_in_new, size: 16.0, color: color),
                    ],
                  ),
                )
              : LogoButton(onPressed: _openArticle),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
