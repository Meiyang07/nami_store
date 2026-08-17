import 'package:flutter/material.dart';

class PromoCodeField extends StatefulWidget {
  final String? appliedCode;
  final Future<bool> Function(String code) onApply;
  final Future<void> Function() onRemove;

  const PromoCodeField({
    super.key,
    required this.appliedCode,
    required this.onApply,
    required this.onRemove,
  });

  @override
  State<PromoCodeField> createState() => _PromoCodeFieldState();
}

class _PromoCodeFieldState extends State<PromoCodeField> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.appliedCode ?? '';
  }

  @override
  void didUpdateWidget(covariant PromoCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appliedCode != widget.appliedCode) {
      _controller.text = widget.appliedCode ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appliedCode != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_outlined),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.appliedCode!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _remove,
              child: const Text('Remove'),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              hintText: 'Promo code',
            ),
            onSubmitted: (_) => _apply(),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: _busy ? null : _apply,
          child: _busy
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('APPLY'),
        ),
      ],
    );
  }

  Future<void> _apply() async {
    final code = _controller.text.trim();
    if (code.isEmpty) return;

    setState(() => _busy = true);
    final success = await widget.onApply(code);

    if (!mounted) return;
    setState(() => _busy = false);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Promo code applied.' : 'Invalid promo code.',
          ),
        ),
      );
  }

  Future<void> _remove() async {
    setState(() => _busy = true);
    await widget.onRemove();

    if (!mounted) return;
    setState(() => _busy = false);
  }
}
