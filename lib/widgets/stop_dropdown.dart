
import 'package:flutter/material.dart';

import '../theme.dart';

class StopOption {
  const StopOption(this.value, this.label);

  /// The stop name in the data language (English).
  final String value;

  /// The stop name in the currently selected app language.
  final String label;
}

/// Text field with a toggle arrow and a floating suggestion list - the
/// website's `.custom-dropdown`.
class StopDropdownField extends StatefulWidget {
  const StopDropdownField({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.enabled,
    required this.optionsFor,
    required this.emptyText,
    required this.onInput,
    required this.onPicked,
    required this.openOnInput,
    required this.canToggle,
    required this.onToggle,
  });

  final TextEditingController controller;
  final String placeholder;
  final bool enabled;

  /// Suggestions for the text currently typed in the field.
  final List<StopOption> Function(String query) optionsFor;
  final String emptyText;

  /// The user typed something (runs before the list is opened).
  final VoidCallback onInput;
  final ValueChanged<StopOption> onPicked;

  /// Whether typing should pop the suggestion list open.
  final bool Function() openOnInput;

  /// Whether the arrow button is allowed to do anything right now.
  final bool Function() canToggle;

  /// Called when the arrow is pressed (used to close the other list).
  final VoidCallback onToggle;

  @override
  State<StopDropdownField> createState() => StopDropdownFieldState();
}

class StopDropdownFieldState extends State<StopDropdownField> {
  static const double _fieldHeight = 54;

  final LayerLink _link = LayerLink();
  final FocusNode _focus = FocusNode();
  OverlayEntry? _barrier;
  OverlayEntry? _list;

  bool get isOpen => _list != null;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _removeEntries();
    _focus.dispose();
    super.dispose();
  }

  void _removeEntries() {
    _barrier?.remove();
    _list?.remove();
    _barrier = null;
    _list = null;
  }

  void close() {
    if (_list == null) return;
    _removeEntries();
  }

  void open() {
    if (!mounted) return;
    if (_list != null) {
      _list!.markNeedsBuild();
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final width = box.size.width;
    final overlay = Overlay.of(context);

    _barrier = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onOutsidePointer,
          child: const SizedBox.expand(),
        ),
      ),
    );

    _list = OverlayEntry(
      builder: (_) => Positioned(
        width: width,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: const Offset(0, _fieldHeight + 6),
          child: _buildList(),
        ),
      ),
    );

    overlay.insert(_barrier!);
    overlay.insert(_list!);
  }

  void _onOutsidePointer(PointerDownEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (box != null && box.attached && box.hasSize) {
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.contains(event.position)) return; // inside the field itself
    }
    close();
  }

  void _pick(StopOption option) {
    widget.controller.text = option.label;
    close();
    widget.onPicked(option);
  }

  void _onChanged(String _) {
    widget.onInput();
    if (widget.openOnInput()) open();
  }

  void _toggle() {
    if (!widget.enabled) return;
    if (!widget.canToggle()) return;
    widget.onToggle();
    if (isOpen) {
      close();
      return;
    }
    open();
    _focus.requestFocus();
  }

  Widget _buildList() {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final options = widget.optionsFor(widget.controller.text);
        return Material(
          type: MaterialType.transparency,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 230),
            decoration: BoxDecoration(
              color: C.white,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: C.border),
              boxShadow: [
                BoxShadow(
                  color: alpha(const Color(0xFF3E2723), 0.16),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: options.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Text(
                        widget.emptyText,
                        style: const TextStyle(color: C.muted, fontSize: 14),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, i) => _OptionTile(
                        label: options[i].label,
                        isLast: i == options.length - 1,
                        onTap: () => _pick(options[i]),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return CompositedTransformTarget(
      link: _link,
      child: Container(
        height: _fieldHeight,
        decoration: BoxDecoration(
          color: widget.enabled ? C.bg : C.disabledField,
          border: Border.all(color: focused ? C.brand : C.border),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 48),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autocorrect: false,
                    enableSuggestions: false,
                    cursorColor: C.brand,
                    style: const TextStyle(fontSize: 15, color: C.text),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: widget.placeholder,
                      hintStyle: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF757575),
                      ),
                    ),
                    onChanged: _onChanged,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              width: 48,
              height: _fieldHeight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggle,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 28,
                  color: widget.enabled ? C.text : C.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatefulWidget {
  const _OptionTile({
    required this.label,
    required this.isLast,
    required this.onTap,
  });

  final String label;
  final bool isLast;
  final VoidCallback onTap;

  @override
  State<_OptionTile> createState() => _OptionTileState();
}

class _OptionTileState extends State<_OptionTile> {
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
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: _down ? C.brandLight : C.white,
          border: widget.isLast
              ? null
              : const Border(bottom: BorderSide(color: C.optionDivider)),
        ),
        child: Text(
          widget.label,
          style: TextStyle(
            fontSize: 15,
            color: _down ? C.brand : C.text,
          ),
        ),
      ),
    );
  }
}
