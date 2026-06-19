import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../fuel_types/providers/fuel_types_provider.dart';

class UpdatePriceScreen extends ConsumerStatefulWidget {
  const UpdatePriceScreen({super.key, required this.stationId});

  final String stationId;

  @override
  ConsumerState<UpdatePriceScreen> createState() => _UpdatePriceScreenState();
}

class _UpdatePriceScreenState extends ConsumerState<UpdatePriceScreen> {
  final _priceController = TextEditingController();
  final _commentController = TextEditingController();
  String? _fuelTypeId;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _priceController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final price = double.tryParse(_priceController.text.trim());
    if (_fuelTypeId == null || price == null || price <= 0) {
      setState(() => _error = 'Invalid input');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(dioProvider).post('/stations/${widget.stationId}/prices', data: {
        'fuelTypeId': _fuelTypeId,
        'price': price,
        if (_commentController.text.trim().isNotEmpty) 'comment': _commentController.text.trim(),
      });
      if (mounted) context.pop(true);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fuelTypesAsync = ref.watch(fuelTypesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.updatePrice)),
      body: fuelTypesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.error)),
        data: (fuelTypes) {
          _fuelTypeId ??= fuelTypes.isNotEmpty ? fuelTypes.first.id : null;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                value: _fuelTypeId,
                decoration: InputDecoration(labelText: l10n.fuelType),
                items: fuelTypes
                    .map((f) => DropdownMenuItem(value: f.id, child: Text(f.code)))
                    .toList(),
                onChanged: (v) => setState(() => _fuelTypeId = v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.priceAmd),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentController,
                decoration: InputDecoration(labelText: l10n.comment),
                maxLines: 2,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.submit),
              ),
            ],
          );
        },
      ),
    );
  }
}
