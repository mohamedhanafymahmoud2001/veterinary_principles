import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

class OtpInputFields extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;

  const OtpInputFields({
    super.key,
    this.length = 6,
    required this.onChanged,
  });

  @override
  State<OtpInputFields> createState() => _OtpInputFieldsState();
}

class _OtpInputFieldsState extends State<OtpInputFields> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _initNodes(widget.length);
  }

  void _initNodes(int count) {
    _controllers = List.generate(count, (_) => TextEditingController());
    _focusNodes = List.generate(count, (idx) {
      return FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _controllers[idx].text.isEmpty &&
              idx > 0) {
            _controllers[idx - 1].clear();
            _focusNodes[idx - 1].requestFocus();
            widget.onChanged(_controllers.map((c) => c.text).join());
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    });
  }

  void _disposeNodes() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
  }

  @override
  void didUpdateWidget(covariant OtpInputFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.length != widget.length) {
      _disposeNodes();
      _initNodes(widget.length);
    }
  }

  @override
  void dispose() {
    _disposeNodes();
    super.dispose();
  }

  void _onChanged(String value, int index) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length == 2 && index < widget.length) {
      // Typing a single new digit into an already-filled box replaces only this box.
      final newDigit = digitsOnly[1];
      _controllers[index].value = TextEditingValue(
        text: newDigit,
        selection: const TextSelection.collapsed(offset: 1),
      );
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (digitsOnly.length > 2) {
      for (int i = 0; i < digitsOnly.length && (index + i) < widget.length; i++) {
        _controllers[index + i].value = TextEditingValue(
          text: digitsOnly[i],
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      final nextIndex = (index + digitsOnly.length).clamp(0, widget.length - 1);
      if (index + digitsOnly.length >= widget.length) {
        _focusNodes[index].unfocus();
      } else {
        _focusNodes[nextIndex].requestFocus();
      }
    } else if (digitsOnly.isNotEmpty) {
      if (_controllers[index].text != digitsOnly) {
        _controllers[index].value = TextEditingValue(
          text: digitsOnly,
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }

    final String code = _controllers.map((c) => c.text).join();
    widget.onChanged(code);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double minGap = 6.0;
          final double maxAvailable = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : widget.length * 54.0;
          final double boxSize =
              ((maxAvailable - minGap * (widget.length - 1)) / widget.length)
                  .clamp(32.0, 48.0);
          final double gap = widget.length > 1
              ? ((maxAvailable - boxSize * widget.length) / (widget.length - 1))
                  .clamp(4.0, 14.0)
              : 0.0;

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.length, (index) {
              return Padding(
                padding: EdgeInsets.only(right: index < widget.length - 1 ? gap : 0),
                child: SizedBox(
                  width: boxSize,
                  height: boxSize.clamp(40.0, 48.0),
                  child: TextFormField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    showCursor: false,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '*',
                      hintStyle: const TextStyle(
                        color: AppColors.textResendGray,
                        fontSize: 18,
                      ),
                      filled: true,
                      fillColor: AppColors.inputBackground,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    onChanged: (value) => _onChanged(value, index),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
