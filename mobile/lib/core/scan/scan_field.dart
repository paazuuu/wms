import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../ui/responsive.dart';

/// A barcode-first text input tuned for warehouse work.
///
/// Works identically for a handheld scanner (types the code + Enter) and manual
/// keying. After each submit it can auto-clear and re-focus so an operator can
/// fire scan-after-scan without touching the screen — the single biggest
/// usability win for a keyboard-wedge scanner on a PC.
class ScanField extends StatefulWidget {
  const ScanField({
    super.key,
    required this.onSubmitted,
    this.controller,
    this.focusNode,
    this.hintText,
    this.autofocus = false,
    this.autofocusOnWide = false,
    this.clearOnSubmit = true,
    this.trailing,
    this.dense = false,
  });

  /// Called with the trimmed value when the field is submitted (Enter / scan).
  final ValueChanged<String> onSubmitted;

  /// Optional external controller. When omitted an internal one is used.
  final TextEditingController? controller;

  /// Optional external focus node. Lets callers re-focus the field after an
  /// async flow (e.g. a quantity dialog) so scan-after-scan keeps working.
  final FocusNode? focusNode;

  /// Placeholder text. Falls back to a localized default when omitted.
  final String? hintText;

  /// Focus the field on first build, unconditionally.
  final bool autofocus;

  /// Focus the field on first build only on a wide (PC) layout. Keeps handheld
  /// filtering tap-free on desktop without popping a keyboard on phones.
  final bool autofocusOnWide;

  /// Clear the text and keep focus after a submit, ready for the next scan.
  final bool clearOnSubmit;

  /// Extra actions rendered inside the field (e.g. a camera button).
  final List<Widget>? trailing;

  /// Compact height for placement in a top bar.
  final bool dense;

  @override
  State<ScanField> createState() => _ScanFieldState();
}

class _ScanFieldState extends State<ScanField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();

  bool _autofocusScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Focus after the first frame rather than via TextField.autofocus. Doing it
    // during the route's entry transition makes Flutter web try to place the
    // caret before layout ("Cannot hit test a render box with no size"), which
    // spams assertions and freezes the screen. A post-frame request runs after
    // the box has a size, so it is safe on every platform.
    if (!_autofocusScheduled) {
      final want = widget.autofocus ||
          (widget.autofocusOnWide && isWideLayout(context));
      if (want) {
        _autofocusScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusNode.requestFocus();
        });
      }
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    widget.onSubmitted(value);
    if (widget.clearOnSubmit) {
      _controller.clear();
      // Keep the caret in the field so the next scan lands here immediately.
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A narrow field (the top bar on a phone, beside the bell and the
    // warehouse) keeps its typing room: the extra buttons go first, then the
    // search button (Enter still searches).
    return LayoutBuilder(builder: (context, box) {
      final room = box.maxWidth;
      final hasTrailing = widget.trailing?.isNotEmpty ?? false;
      // The camera matters more on a phone than the search button.
      final showTrailing = !room.isFinite || room >= 150;
      final showSearch = !room.isFinite || room >= (hasTrailing ? 210 : 150);
      return _field(l10n, showTrailing: showTrailing, showSearch: showSearch);
    });
  }

  Widget _field(AppLocalizations l10n, {required bool showTrailing, required bool showSearch}) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      // Focus is requested post-frame in didChangeDependencies, not here, to
      // avoid a web hit-test assertion during route transitions.
      autofocus: false,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _submit(),
      style: const TextStyle(fontFamily: AppFonts.mono, letterSpacing: 0.5),
      inputFormatters: [
        // Strip stray newlines/tabs some scanners append before Enter.
        FilteringTextInputFormatter.deny(RegExp(r'[\n\r\t]')),
      ],
      decoration: InputDecoration(
        isDense: widget.dense,
        hintText: widget.hintText ?? l10n.scanOrTypeBarcode,
        prefixIcon: const Icon(Icons.qr_code_scanner_outlined),
        contentPadding: widget.dense
            ? const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.md)
            : null,
        suffixIcon: !showTrailing && !showSearch
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showTrailing) ...?widget.trailing,
                  if (showSearch)
                    IconButton(
                      tooltip: l10n.search,
                      icon: const Icon(Icons.search),
                      onPressed: _submit,
                    ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ),
      ),
    );
  }
}
