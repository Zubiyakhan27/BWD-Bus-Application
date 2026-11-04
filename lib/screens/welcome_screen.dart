import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/welcome_texts.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/welcome_decor.dart';
import 'transport_select_screen.dart';

/// Port of index.html - language selection.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _select(BuildContext context, String code) {
    AppState.instance.setLang(code);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TransportSelectScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final lang = AppState.instance.lang;
        String tx(String key) =>
            welcomeTexts[key]?[lang] ?? welcomeTexts[key]?['en'] ?? '';

        final width = MediaQuery.of(context).size.width;
        final small = width <= 360;
        final compact = width <= 480;

        final double logo = small ? 155 : (compact ? 180 : 220);
        final double brandSize = small ? 27 : (compact ? 30 : 34);
        final double titleSize = small ? 18 : (compact ? 20 : 22);
        final double buttonMax = compact ? 300 : 320;
        final double buttonHeight = compact ? 52 : 54;
        final double buttonFont = compact ? 15 : 16;
        final double sidePad = compact ? 18 : 20;

        Widget languageButton(String label, String code) {
          return BwdButton(
            label: label,
            onTap: () => _select(context, code),
            color: W.brown,
            pressedColor: W.buttonHover,
            borderColor: W.brown,
            radius: 10,
            width: double.infinity,
            height: buttonHeight,
            textStyle: welcomeStyle(
              size: buttonFont,
              weight: FontWeight.w600,
              color: W.white,
            ),
          );
        }

        final content = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // logo is left exactly as it was
              BwdLogo(size: logo),
              const SizedBox(height: 4),
              Text(
                tx('brand-name'),
                textAlign: TextAlign.center,
                style: welcomeStyle(
                  size: brandSize,
                  weight: FontWeight.w700,
                  color: W.brown,
                  height: 1.2,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 64,
                height: 3,
                decoration: BoxDecoration(
                  color: W.gold,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                tx('welcome-title'),
                textAlign: TextAlign.center,
                style: welcomeStyle(
                  size: titleSize,
                  weight: FontWeight.w600,
                  color: W.darkBrown,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tx('subtitle'),
                textAlign: TextAlign.center,
                style: welcomeStyle(
                  size: 15,
                  weight: FontWeight.w400,
                  color: W.subtitle,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                tx('choose-language'),
                textAlign: TextAlign.center,
                style: welcomeStyle(
                  size: 16,
                  weight: FontWeight.w600,
                  color: W.brown,
                ),
              ),
              const SizedBox(height: 15),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: buttonMax),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    languageButton('English', 'en'),
                    const SizedBox(height: 12),
                    languageButton('मराठी', 'mr'),
                    const SizedBox(height: 12),
                    languageButton('हिन्दी', 'hi'),
                  ],
                ),
              ),
            ],
          ),
        );

        return Scaffold(
          backgroundColor: W.background,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: Stack(
                    children: [
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: JourneyStrip(),
                      ),
                      const Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: RoadStrip(),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                          minWidth: constraints.maxWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            sidePad,
                            kJourneyStripHeight + 6,
                            sidePad,
                            kRoadStripHeight + 2,
                          ),
                          child: Center(child: content),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
