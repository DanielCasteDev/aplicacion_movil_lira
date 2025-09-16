import 'package:flutter/material.dart';

/// Widget personalizado que envuelve TextFormField para evitar conflictos
/// con SystemContextMenu y mejorar la estabilidad
class SafeTextFormField extends StatefulWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function()? onTap;
  final bool enabled;
  final int? maxLines;
  final TextStyle? style;
  final InputDecoration? decoration;
  final FocusNode? focusNode;

  const SafeTextFormField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.onTap,
    this.enabled = true,
    this.maxLines = 1,
    this.style,
    this.decoration,
    this.focusNode,
  });

  @override
  State<SafeTextFormField> createState() => _SafeTextFormFieldState();
}

class _SafeTextFormFieldState extends State<SafeTextFormField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      enabled: widget.enabled,
      maxLines: widget.maxLines,
      style: widget.style,
      // Configuración para evitar conflictos con SystemContextMenu
      enableInteractiveSelection: true,
      enableSuggestions: false,
      autocorrect: false,
      decoration: widget.decoration ?? _buildDefaultDecoration(),
    );
  }

  InputDecoration _buildDefaultDecoration() {
    return InputDecoration(
      labelText: widget.labelText,
      hintText: widget.hintText,
      prefixIcon:
          widget.prefixIcon != null
              ? Icon(
                widget.prefixIcon,
                color:
                    _isFocused ? Colors.orange.shade400 : Colors.grey.shade600,
              )
              : null,
      suffixIcon:
          widget.suffixIcon != null
              ? IconButton(
                icon: Icon(
                  widget.suffixIcon,
                  color:
                      _isFocused
                          ? Colors.orange.shade400
                          : Colors.grey.shade600,
                ),
                onPressed: widget.onSuffixIconPressed,
              )
              : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.orange.shade400, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    );
  }
}
