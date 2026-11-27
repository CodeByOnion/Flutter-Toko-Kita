import 'package:flutter/material.dart';

class SuccessDialog extends StatelessWidget {
  final String description;
  final VoidCallback? okClick;

  const SuccessDialog({
    super.key,
    required this.description,
    this.okClick,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'SUKSES',
        style: TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(description, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            okClick?.call();
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
