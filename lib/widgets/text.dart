import 'package:flutter/material.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    required this.hint,
    required this.controller,
    super.key,
    this.obscure = false,
    this.validator,
    this.onValidationChanged,
    this.externalErrorMessage,
  });

  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final String? Function(String)? validator;
  final VoidCallback? onValidationChanged;
  final String? externalErrorMessage;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  String? _errorMessage;

  void _validate() {
    if (widget.validator != null) {
      setState(() {
        _errorMessage = widget.validator!(widget.controller.text);
      });
      widget.onValidationChanged?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayError = widget.externalErrorMessage ?? _errorMessage;
    return TextField(
      controller: widget.controller,
      obscureText: widget.obscure,
      onChanged: (_) => _validate(),
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: displayError != null ? Colors.red : Colors.grey,
          ),
        ),
        hintText: widget.hint,
        errorText: displayError,
        errorMaxLines: 2,
      ),
    );
  }
}
