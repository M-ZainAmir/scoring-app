import 'package:flutter/material.dart';

class LoadingButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;
  final String text;

  const LoadingButton({required this.loading, required this.onPressed, required this.text});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading ? SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2,)) : Text(text),
      style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 48)),
    );
  }
}
