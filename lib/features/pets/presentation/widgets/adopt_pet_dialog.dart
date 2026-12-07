import 'package:flutter/material.dart';

class AdoptPetDialog extends StatefulWidget {
  const AdoptPetDialog({super.key, required this.isFree});

  final bool isFree;

  @override
  State<AdoptPetDialog> createState() => _AdoptPetDialogState();
}

class _AdoptPetDialogState extends State<AdoptPetDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isFree ? 'Adopsi Gratis' : 'Adopsi Peliharaan Baru'),
      content: SingleChildScrollView(
        child: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Nama Peliharaan',
            helperText: widget.isFree
                ? '1–12 karakter (Gratis)'
                : '1–12 karakter (150 koin)',
            border: const OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Adopsi')),
      ],
    );
  }
}
