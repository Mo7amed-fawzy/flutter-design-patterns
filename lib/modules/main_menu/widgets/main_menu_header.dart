import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../constants/constants.dart';
import '../../../../themes.dart';
import '../../../../widgets/heartbeat_animation.dart';
import '../../../helpers/helpers.dart';
import '../../../widgets/logo_button.dart';

class MainMenuHeader extends StatelessWidget {
  const MainMenuHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > LayoutConstants.screenDesktop;

        return Column(
          crossAxisAlignment: isDesktop ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: isDesktop ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'design patterns',
                    style: Theme.of(context).textTheme.headlineMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: LayoutConstants.spaceS),
                const LogoButton(onPressed: UrlLauncher.launchFlutterDesignPatternsIntroductionPage),
              ],
            ),
            const SizedBox(height: LayoutConstants.spaceS),
            Text(
              'شرح بسيط، أمثلة حقيقية، وكود جاهز — باللهجة المصرية.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: appMutedForeground),
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            Row(
              mainAxisAlignment: isDesktop ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Text('اتعمل بـ Flutter و', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(width: 6),
                const Padding(
                  padding: EdgeInsets.only(bottom: LayoutConstants.paddingS),
                  child: HeartbeatAnimation(child: FaIcon(FontAwesomeIcons.solidHeart, color: appAccent)),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      text: 'من ',
                      style: Theme.of(context).textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: 'Mangirdas Kazlauskas',
                          style: const TextStyle(color: appPrimary, decoration: TextDecoration.underline),
                          recognizer: TapGestureRecognizer()..onTap = UrlLauncher.launchPersonalPage,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
