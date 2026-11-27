import 'package:flutter/material.dart';

class WarningDialog extends StatelessWidget {
  final String description;
  final VoidCallback? okClick;

  const WarningDialog({
    super.key,
    required this.description,
    this.okClick,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'GAGAL',
        style: TextStyle(
          color: Colors.red,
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
