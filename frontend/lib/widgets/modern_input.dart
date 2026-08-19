import 'package:flutter/material.dart';
import '../constants.dart';

class ModernTextInput extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool obscure;
  final String? Function(String?)? validator;
  final int? maxLines;
  final int? minLines;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final String? helperText;
  final bool isRequired;

  const ModernTextInput({
    Key? key,
    required this.label,
    this.hint,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    this.validator,
    this.maxLines = 1,
    this.minLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.helperText,
    this.isRequired = false,
  }) : super(key: key);

  @override
  State<ModernTextInput> createState() => _ModernTextInputState();
}

class _ModernTextInputState extends State<ModernTextInput> {
  late bool _isObscure;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _isObscure = widget.obscure;
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.label,
                style: const TextStyle(
                  color: kTextPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: kErrorText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: kSpacingM),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          obscureText: _isObscure,
          maxLines: _isObscure ? 1 : widget.maxLines,
          minLines: _isObscure ? 1 : widget.minLines,
          validator: widget.validator,
          style: const TextStyle(
            color: kTextPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: kTextTertiary, fontSize: 15),
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, color: kTextSecondary, size: 20)
                : null,
            suffixIcon: widget.suffixIcon != null
                ? GestureDetector(
                    onTap: widget.onSuffixIconTap,
                    child: Icon(
                      widget.suffixIcon,
                      color: kTextSecondary,
                      size: 20,
                    ),
                  )
                : null,
            helperText: widget.helperText,
            helperStyle: const TextStyle(color: kTextTertiary, fontSize: 12),
            filled: true,
            fillColor: kSurface,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
              borderSide: const BorderSide(color: kBorder, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
              borderSide: const BorderSide(color: kPrimary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
              borderSide: const BorderSide(color: kErrorText, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
              borderSide: const BorderSide(color: kErrorText, width: 2),
            ),
            errorStyle: const TextStyle(color: kErrorText, fontSize: 12),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: kSpacingL,
              vertical: kSpacingM,
            ),
          ),
        ),
      ],
    );
  }
}

class ModernDropdown<T> extends StatefulWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? hint;
  final bool isRequired;
  final IconData? prefixIcon;

  const ModernDropdown({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.isRequired = false,
    this.prefixIcon,
  }) : super(key: key);

  @override
  State<ModernDropdown> createState() => _ModernDropdownState();
}

class _ModernDropdownState<T> extends State<ModernDropdown<T>> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.label,
                style: const TextStyle(
                  color: kTextPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: kErrorText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: kSpacingM),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: kBorder, width: 1.5),
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            color: kSurface,
          ),
          child: DropdownButton<T>(
            value: widget.value,
            items: widget.items,
            onChanged: widget.onChanged,
            hint: Text(
              widget.hint ?? 'Select an option',
              style: const TextStyle(color: kTextTertiary),
            ),
            underline: SizedBox(),
            isExpanded: true,
            icon: const Icon(Icons.expand_more, color: kTextSecondary),
            style: const TextStyle(
              color: kTextPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
