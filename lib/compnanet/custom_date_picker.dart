import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'custom_text_field.dart';

class CustomDatePicker extends StatefulWidget {
  final DateTime? selectedDate;
  final String hintText;
  final ValueChanged<DateTime> onDateSelected;
  final FormFieldValidator<String>? validator;

  const CustomDatePicker({
    super.key,
    required this.selectedDate,
    required this.hintText,
    required this.onDateSelected,
    this.validator,
  });

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatDate(widget.selectedDate));
    _focusNode = FocusNode(canRequestFocus: false);
  }

  @override
  void didUpdateWidget(covariant CustomDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != oldWidget.selectedDate) {
      // Defer update to after the current build phase to avoid
      // "setState() called during build" error.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.text = _formatDate(widget.selectedDate);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final ThemeData theme = Theme.of(context);
    final DateTime firstDate = DateTime(1900);
    final DateTime lastDate = DateTime.now();
    DateTime initialDate =
        widget.selectedDate ?? DateTime(lastDate.year - 20, lastDate.month, lastDate.day);
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary, // header background color
              onPrimary: AppColors.white, // header text color
              onSurface: AppColors.darkBackground, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary, // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (!mounted) return;
    if (picked != null && picked != widget.selectedDate) {
      _controller.text = _formatDate(picked);
      widget.onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: _controller,
      focusNode: _focusNode,
      hintText: widget.hintText,
      readOnly: true,
      onTap: () => _selectDate(context),
      validator: widget.validator,
      suffixIcon: const Icon(
        Icons.calendar_today_outlined,
        color: AppColors.primary,
        size: 20,
      ),
    );
  }
}
