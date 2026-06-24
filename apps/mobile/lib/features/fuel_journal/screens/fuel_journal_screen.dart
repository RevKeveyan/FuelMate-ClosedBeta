import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../../fuel_types/providers/fuel_types_provider.dart';

class FuelJournalScreen extends ConsumerStatefulWidget {
  const FuelJournalScreen({super.key});

  @override
  ConsumerState<FuelJournalScreen> createState() => _FuelJournalScreenState();
}

class _FuelJournalScreenState extends ConsumerState<FuelJournalScreen> {
  List<Map<String, dynamic>> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await ref.read(dioProvider).get('/fuel-entries');
      setState(() {
        _entries = (response.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _showAddForm() async {
    final carsResp = await ref.read(dioProvider).get('/cars');
    final cars = (carsResp.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
    if (cars.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.noCars)),
        );
      }
      return;
    }
    final fuelTypes = await ref.read(fuelTypesProvider.future);
    if (fuelTypes.isEmpty) return;
    final activeCar = cars.firstWhere((c) => c['isActive'] == true, orElse: () => cars.first);
    final odometerCtrl = TextEditingController();
    final quantityCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    String fuelTypeId = fuelTypes.first.id;

    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add fuel entry'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Car: ${activeCar['make']} ${activeCar['model']}'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: fuelTypeId,
                items: fuelTypes.map((f) => DropdownMenuItem(value: f.id, child: Text(f.code))).toList(),
                onChanged: (v) => fuelTypeId = v ?? fuelTypeId,
              ),
              TextField(controller: odometerCtrl, decoration: const InputDecoration(labelText: 'Odometer'), keyboardType: TextInputType.number),
              TextField(controller: quantityCtrl, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price per unit'), keyboardType: TextInputType.number),
              TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Total amount'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );

    if (saved != true) return;
    await ref.read(dioProvider).post('/fuel-entries', data: {
      'carId': activeCar['id'],
      'fuelTypeId': fuelTypeId,
      'odometer': int.parse(odometerCtrl.text),
      'quantity': double.parse(quantityCtrl.text),
      'pricePerUnit': double.parse(priceCtrl.text),
      'totalAmount': double.parse(amountCtrl.text),
      'filledAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _load();
  }

  Future<void> _delete(String id) async {
    await ref.read(dioProvider).delete('/fuel-entries/$id');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CsScreenScaffold(
      body: Column(
        children: [
          CsBackHeader(
            title: l10n.fuelJournal,
            actions: [
              IconButton(icon: const Icon(Symbols.add), onPressed: _showAddForm),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? Center(child: Text(l10n.noEntries))
                    : ListView.builder(
                        itemCount: _entries.length,
                        itemBuilder: (_, i) {
                          final e = _entries[i];
                          return ListTile(
                            title: Text('${e['quantity']} L — ${e['totalAmount']} AMD'),
                            subtitle: Text(
                              'Odometer: ${e['odometer']}'
                              '${e['consumptionPer100'] != null ? ' | ${(e['consumptionPer100'] as num).toStringAsFixed(2)} L/100km' : ''}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Symbols.close),
                              onPressed: () => _delete(e['id'] as String),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
