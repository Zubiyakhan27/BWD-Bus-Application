import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/transport_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'transport_screen.dart';

/// Port of Page_2.html - choose TMT / KDMT / ST.
class TransportSelectScreen extends StatefulWidget {
  const TransportSelectScreen({super.key});

  @override
  State<TransportSelectScreen> createState() => _TransportSelectScreenState();
}

class _TransportSelectScreenState extends State<TransportSelectScreen> {

  String? _selected = AppState.instance.selectedTransport;

  void _choose(String id) {
    setState(() => _selected = id);
    AppState.instance.setTransport(id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransportScreen(transportId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final lang = AppState.instance.lang;
        final t = DataRepository.page2(lang);
        String tx(String key) => t[key] ?? '';

        final width = MediaQuery.of(context).size.width;

        return Scaffold(
          backgroundColor: C.bg,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: AppHeader(
                    brandLetterSpacing: 0.5,
                    controls: [
                      SelectBox(
                        value: lang,
                        items: const [
                          MapEntry('en', 'English'),
                          MapEntry('hi', 'हिंदी'),
                          MapEntry('mr', 'मराठी'),
                        ],
                        onChanged: AppState.instance.setLang,
                      ),
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      Expanded(child: _main(width, tx)),
                      SiteFooter(
                        label: tx('disclaimerLabel'),
                        text: tx('disclaimer'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _main(double width, String Function(String) tx) {
    final small = width <= 400;
    final grid = width >= 600;
    final big = width >= 1000;

    final double padTop = big ? 70 : (small ? 40 : 60);
    final double sidePad = small ? 15 : 20;
    final double padBottom = small ? 40 : 60;
    final double gap = big ? 25 : 20;
    final double maxWidth = grid ? (big ? 1050 : 900) : 420;
    final double minHeight = big ? 260 : (grid ? 230 : (small ? 175 : 190));
    final double iconSize = big ? 48 : 42;
    final double titleSize = big ? 27 : 24;

    Widget card(String id, String title, String l1, String l2) {
      return _TransportCard(
        title: title,
        line1: l1,
        line2: l2,
        selected: _selected == id,
        minHeight: minHeight,
        iconSize: iconSize,
        titleSize: titleSize,
        onTap: () => _choose(id),
      );
    }

    final cards = <Widget>[
      card('tmt', 'TMT', tx('tmt1'), tx('tmt2')),
      card('kdmt', 'KDMT', tx('kdmt1'), tx('kdmt2')),
      card('st', 'ST', tx('st1'), tx('st2')),
    ];

    final Widget cardArea;
    if (grid) {
      cardArea = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: cards[i]),
            ],
          ],
        ),
      );
    } else {
      cardArea = Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            cards[i],
          ],
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(sidePad, padTop, sidePad, padBottom),
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tx('mainTitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: C.brand,
                fontSize: small ? 29 : 36,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tx('subTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: C.text, fontSize: 15),
            ),
            const SizedBox(height: 40),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SizedBox(width: double.infinity, child: cardArea),
            ),
            const SizedBox(height: 25),
            BwdButton(
              label: tx('back'),
              onTap: () => Navigator.of(context).maybePop(),
              color: C.brand,
              pressedColor: C.backHover,
              radius: 10,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              textStyle: const TextStyle(
                color: C.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransportCard extends StatelessWidget {
  const _TransportCard({
    required this.title,
    required this.line1,
    required this.line2,
    required this.selected,
    required this.minHeight,
    required this.iconSize,
    required this.titleSize,
    required this.onTap,
  });

  final String title;
  final String line1;
  final String line2;
  final bool selected;
  final double minHeight;
  final double iconSize;
  final double titleSize;
  final VoidCallback onTap;

  // CSS grayscale(1)
  static const List<double> _gray = <double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final main = selected ? C.white : C.text;
    final titleColor = selected ? C.white : C.brand;
    final soft = alpha(main, 0.85);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 250),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: double.infinity,
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: selected ? C.brand : C.bg,
            border: Border.all(
              color: selected ? C.brand : C.border,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? alpha(C.brand, 0.25)
                    : alpha(const Color(0xFF3E2723), 0.05),
                blurRadius: selected ? 28 : 12,
                offset: Offset(0, selected ? 12 : 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorFiltered(
                colorFilter: const ColorFilter.matrix(_gray),
                child: Text('🚌', style: TextStyle(fontSize: iconSize)),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: titleColor,
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                line1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: main,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                line2,
                textAlign: TextAlign.center,
                style: TextStyle(color: soft, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
