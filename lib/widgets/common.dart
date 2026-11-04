import 'package:flutter/material.dart';

import '../theme.dart';

/// Same logo URL the website uses. For offline use, drop the file in
/// assets/images/logo.jpg - the asset is tried first.
const String kLogoUrl = 'https://i.postimg.cc/7YGZXm10/Logo.jpg';

class BwdLogo extends StatelessWidget {
  const BwdLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/logo.jpg',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) => Image.network(
          kLogoUrl,
          fit: BoxFit.contain,
          // On the web, use a plain <img> so the logo loads without CORS.
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          errorBuilder: (context, error, stack) => Icon(
            Icons.directions_bus_rounded,
            size: size * 0.6,
            color: C.brand,
          ),
        ),
      ),
    );
  }
}

/// `.top-header` of the website: logo + "BWD बस" on the left, controls right.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.controls,
    this.brandLetterSpacing = 0,
  });

  final List<Widget> controls;
  final double brandLetterSpacing;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final compact = width <= 480;

    final controlRow = <Widget>[];
    for (var i = 0; i < controls.length; i++) {
      if (i > 0) controlRow.add(SizedBox(width: compact ? 8 : 12));
      controlRow.add(controls[i]);
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 85),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 15 : width * 0.07,
        vertical: compact ? 12 : 15,
      ),
      decoration: const BoxDecoration(
        color: C.bg,
        border: Border(bottom: BorderSide(color: C.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BwdLogo(size: compact ? 42 : 50),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'BWD बस',
                    style: TextStyle(
                      color: C.brand,
                      fontSize: compact ? 16 : 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: brandLetterSpacing,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(mainAxisSize: MainAxisSize.min, children: controlRow),
        ],
      ),
    );
  }
}

/// Styled stand-in for the website's `<select class="selector">`.
class SelectBox extends StatelessWidget {
  const SelectBox({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;

  /// (value, label) pairs.
  final List<MapEntry<String, String>> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.width <= 480;
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: C.bg,
        border: Border.all(color: C.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          dropdownColor: C.bg,
          iconEnabledColor: C.brand,
          style: TextStyle(
            color: C.brand,
            fontSize: compact ? 13 : 14,
            fontWeight: FontWeight.w600,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<String>(
                value: item.key,
                child: Text(item.value),
              ),
          ],
          onChanged: (v) {
            if (v != null && v != value) onChanged(v);
          },
        ),
      ),
    );
  }
}

/// A box with a 4px brand-coloured left edge, a 1px border and rounded
/// corners (used by the disclaimer and the frequent-service block).
class LeftAccentBox extends StatelessWidget {
  const LeftAccentBox({
    super.key,
    required this.child,
    required this.background,
    this.padding = const EdgeInsets.all(14),
    this.shadows = const <BoxShadow>[],
  });

  final Widget child;
  final Color background;
  final EdgeInsets padding;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: C.border),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: C.brand),
              Expanded(child: Padding(padding: padding, child: child)),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.site-footer` with the disclaimer.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key, required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: const BoxDecoration(
        color: C.brandLight,
        border: Border(top: BorderSide(color: C.border, width: 2)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: LeftAccentBox(
            background: C.card,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shadows: [
              BoxShadow(
                color: alpha(const Color(0xFF3E2723), 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            child: SizedBox(
              width: double.infinity,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: label,
                      style: const TextStyle(
                        color: C.brand,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const TextSpan(text: ' '),
                    TextSpan(text: text),
                  ],
                ),
                style: const TextStyle(
                  color: C.muted,
                  fontSize: 13.6,
                  height: 1.7,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Solid button with a darker pressed colour (the website's :hover/:active).
class BwdButton extends StatefulWidget {
  const BwdButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    required this.pressedColor,
    required this.radius,
    required this.textStyle,
    this.width,
    this.height,
    this.padding,
    this.borderColor,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color pressedColor;
  final double radius;
  final TextStyle textStyle;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final Color? borderColor;

  @override
  State<BwdButton> createState() => _BwdButtonState();
}

class _BwdButtonState extends State<BwdButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.99 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _down ? widget.pressedColor : widget.color,
            borderRadius: BorderRadius.circular(widget.radius),
            border: widget.borderColor == null
                ? null
                : Border.all(color: widget.borderColor!),
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: widget.textStyle,
          ),
        ),
      ),
    );
  }
}
