import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../../fuel_types/providers/fuel_types_provider.dart';

class CarsScreen extends ConsumerStatefulWidget {
  const CarsScreen({super.key});

  @override
  ConsumerState<CarsScreen> createState() => _CarsScreenState();
}

class _CarsScreenState extends ConsumerState<CarsScreen> {
  List<Map<String, dynamic>> _cars = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await ref.read(dioProvider).get('/cars');
      setState(() {
        _cars = (response.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _showForm([Map<String, dynamic>? car]) async {
    final fuelTypes = await ref.read(fuelTypesProvider.future);
    final makeCtrl = TextEditingController(text: car?['make']?.toString() ?? '');
    final modelCtrl = TextEditingController(text: car?['model']?.toString() ?? '');
    final yearCtrl = TextEditingController(text: car?['year']?.toString() ?? '');
    final tankCtrl = TextEditingController(text: car?['tankVolume']?.toString() ?? '');
    String? fuelTypeId = car?['fuelTypeId']?.toString() ?? (fuelTypes.isNotEmpty ? fuelTypes.first.id : null);

    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(car == null ? 'Add car' : 'Edit car'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: makeCtrl, decoration: const InputDecoration(labelText: 'Make')),
              TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Model')),
              TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Year'), keyboardType: TextInputType.number),
              TextField(controller: tankCtrl, decoration: const InputDecoration(labelText: 'Tank volume'), keyboardType: TextInputType.number),
              DropdownButtonFormField<String>(
                value: fuelTypeId,
                items: fuelTypes.map((f) => DropdownMenuItem(value: f.id, child: Text(f.code))).toList(),
                onChanged: (v) => fuelTypeId = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved != true) return;
    final data = {
      'make': makeCtrl.text.trim(),
      'model': modelCtrl.text.trim(),
      if (yearCtrl.text.isNotEmpty) 'year': int.tryParse(yearCtrl.text),
      if (tankCtrl.text.isNotEmpty) 'tankVolume': double.tryParse(tankCtrl.text),
      if (fuelTypeId != null) 'fuelTypeId': fuelTypeId,
    };
    if (car == null) {
      await ref.read(dioProvider).post('/cars', data: data);
    } else {
      await ref.read(dioProvider).patch('/cars/${car['id']}', data: data);
    }
    await _load();
  }

  Future<void> _setActive(String id) async {
    await ref.read(dioProvider).post('/cars/$id/set-active');
    await _load();
  }

  Future<void> _delete(String id) async {
    await ref.read(dioProvider).delete('/cars/$id');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CsScreenScaffold(
      body: Column(
        children: [
          CsBackHeader(
            title: l10n.myCar,
            actions: [
              IconButton(icon: const Icon(Symbols.add), onPressed: () => _showForm()),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _cars.isEmpty
                    ? Center(child: Text(l10n.noCars))
                    : ListView.builder(
                        itemCount: _cars.length,
                        itemBuilder: (_, i) {
                          final car = _cars[i];
                          final active = car['isActive'] == true;
                          return ListTile(
                            title: Text('${car['make']} ${car['model']}'),
                            subtitle: Text(active ? 'Active' : 'Tap to activate'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!active)
                                  IconButton(
                                    icon: const Icon(Symbols.check_circle),
                                    onPressed: () => _setActive(car['id'] as String),
                                  ),
                                IconButton(
                                  icon: const Icon(Symbols.edit),
                                  onPressed: () => _showForm(car),
                                ),
                                IconButton(
                                  icon: const Icon(Symbols.close),
                                  onPressed: () => _delete(car['id'] as String),
                                ),
                              ],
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
