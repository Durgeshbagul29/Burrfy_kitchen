import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

/// A 4-digit (configurable) OTP input with auto-advance, backspace retreat,
/// and clipboard paste distribution.
class OtpPinInput extends StatefulWidget {
  const OtpPinInput({
    super.key,
    this.length = 4,
    this.hasError = false,
    this.enabled = true,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final bool hasError;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpPinInput> createState() => OtpPinInputState();
}

class OtpPinInputState extends State<OtpPinInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyboardFocusNodes;

  @override
  void initState() {
    super.initState();
    _controllers =
        List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    _keyboardFocusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    widget.onChanged?.call('');
    if (mounted && _focusNodes.isNotEmpty) {
      _focusNodes.first.requestFocus();
    }
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _applyPaste(int startIndex, String pasted) {
    final digits = pasted.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;

    var idx = startIndex;
    for (var i = 0; i < digits.length && idx < widget.length; i++, idx++) {
      _controllers[idx].text = digits[i];
    }

    final code = _code;
    widget.onChanged?.call(code);

    if (idx < widget.length) {
      _focusNodes[idx].requestFocus();
    } else {
      _focusNodes.last.unfocus();
      if (code.length == widget.length) {
        widget.onCompleted?.call(code);
      }
    }
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      _applyPaste(index, value);
      return;
    }

    final code = _code;
    widget.onChanged?.call(code);

    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        if (code.length == widget.length) {
          widget.onCompleted?.call(code);
        }
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    for (final k in _keyboardFocusNodes) {
      k.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (index) {
        final borderColor = widget.hasError
            ? AppColors.error
            : _focusNodes[index].hasFocus
                ? AppColors.primary
                : theme.dividerColor;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: index == 0 || index == widget.length - 1
                ? AppSizes.xs
                : AppSizes.sm,
          ),
          child: SizedBox(
            width: 60,
            height: 64,
            child: KeyboardListener(
              focusNode: _keyboardFocusNodes[index],
              onKeyEvent: (event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.backspace &&
                    _controllers[index].text.isEmpty &&
                    index > 0) {
                  _controllers[index - 1].clear();
                  _focusNodes[index - 1].requestFocus();
                  widget.onChanged?.call(_code);
                }
              },
              child: Focus(
                onFocusChange: (_) => setState(() {}),
                child: TextField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  enabled: widget.enabled,
                  autofocus: index == 0,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  textInputAction: index == widget.length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    filled: true,
                    fillColor: isDark
                        ? theme.cardColor
                        : widget.hasError
                            ? AppColors.error.withValues(alpha: 0.05)
                            : theme.scaffoldBackgroundColor,
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusLg),
                      borderSide: BorderSide(color: borderColor, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusLg),
                      borderSide: BorderSide(
                        color: widget.hasError
                            ? AppColors.error
                            : AppColors.primary,
                        width: 2,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusLg),
                      borderSide: BorderSide(
                        color: theme.dividerColor.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  onChanged: (value) => _onChanged(index, value),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
