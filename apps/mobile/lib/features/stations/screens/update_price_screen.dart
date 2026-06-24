import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/theme/carspace_typography.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_fuel_chip_row.dart';
import '../../../core/widgets/cs_numeric_keypad.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/widgets/cs_success_overlay.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../fuel_types/providers/fuel_types_provider.dart';

class UpdatePriceScreen extends ConsumerStatefulWidget {
  const UpdatePriceScreen({super.key, required this.stationId});

  final String stationId;

  @override
  ConsumerState<UpdatePriceScreen> createState() => _UpdatePriceScreenState();
}

class _UpdatePriceScreenState extends ConsumerState<UpdatePriceScreen> {
  final _commentController = TextEditingController();
  final _picker = ImagePicker();
  String? _fuelTypeId;
  String? _selectedFuelCode;
  String _priceDigits = '';
  bool _correctingOutdated = false;
  bool _submitting = false;
  bool _showSuccess = false;
  String? _error;
  String? _stationName;
  Map<String, dynamic>? _station;
  File? _photoFile;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadStation();
  }

  Future<void> _loadStation() async {
    try {
      final response = await ref.read(dioProvider).get('/stations/${widget.stationId}');
      if (mounted) {
        final data = response.data as Map<String, dynamic>;
        setState(() {
          _station = data;
          _stationName = data['name']?.toString();
        });
      }
    } catch (_) {}
  }

  void _appendDigit(String digit) {
    if (digit == '.' && _priceDigits.contains('.')) return;
    setState(() => _priceDigits += digit);
  }

  void _backspace() {
    if (_priceDigits.isEmpty) return;
    setState(() => _priceDigits = _priceDigits.substring(0, _priceDigits.length - 1));
  }

  Map<String, dynamic>? _currentPriceForFuel(String? fuelTypeId) {
    if (_station == null || fuelTypeId == null) return null;
    final prices = (_station!['currentPrices'] as List<dynamic>?) ?? [];
    for (final p in prices) {
      final price = p as Map<String, dynamic>;
      if (price['fuelType']?['id']?.toString() == fuelTypeId) return price;
    }
    return null;
  }

  Future<void> _attachPhoto() async {
    final image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (image != null && mounted) {
      setState(() => _photoFile = File(image.path));
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final price = double.tryParse(_priceDigits);
    if (_fuelTypeId == null || price == null || price <= 0) {
      setState(() => _error = l10n.invalidInput);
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
        if (_correctingOutdated) 'correctingOutdated': true,
      });
      if (mounted) {
        setState(() {
          _submitting = false;
          _showSuccess = true;
        });
        await Future.delayed(const Duration(milliseconds: 1200));
        if (mounted) context.pop(true);
      }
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
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);

    return CsScreenScaffold(
      body: Stack(
        children: [
          fuelTypesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(child: Text(l10n.error)),
            data: (fuelTypes) {
              _fuelTypeId ??= fuelTypes.isNotEmpty ? fuelTypes.first.id : null;
              _selectedFuelCode ??= fuelTypes.isNotEmpty ? fuelTypes.first.code : null;
              final currentPrice = _currentPriceForFuel(_fuelTypeId);

              return Column(
                children: [
                  CsBackHeader(
                    title: l10n.updatePrice,
                    subtitle: _stationName,
                    onBack: () => context.pop(),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        CsFuelChipRow(
                          allLabel: '',
                          fuelCodes: fuelTypes.map((f) => f.code).toList(),
                          selectedCode: _selectedFuelCode,
                          showAllChip: false,
                          onSelected: (code) {
                            final ft = fuelTypes.firstWhere((f) => f.code == code);
                            setState(() {
                              _fuelTypeId = ft.id;
                              _selectedFuelCode = ft.code;
                            });
                          },
                        ),
                        if (currentPrice != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Symbols.local_gas_station, color: colors.primary, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(l10n.currentPrice, style: theme.textTheme.titleSmall),
                                ),
                                Text(
                                  '${currentPrice['price']} AMD',
                                  style: CarSpaceTypography.priceStyle(colors, size: 18),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            _priceDigits.isEmpty ? '0' : _priceDigits,
                            style: CarSpaceTypography.priceStyle(colors, size: 42),
                          ),
                        ),
                        Text(
                          'AMD/L',
                          textAlign: TextAlign.center,
                          style: CarSpaceTypography.priceLabel(colors),
                        ),
                        const SizedBox(height: 20),
                        CsNumericKeypad(
                          onDigit: _appendDigit,
                          onBackspace: _backspace,
                          onDecimal: () => _appendDigit('.'),
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.correctingOutdated, style: theme.textTheme.bodyMedium),
                          value: _correctingOutdated,
                          activeColor: colors.primary,
                          onChanged: (v) => setState(() => _correctingOutdated = v),
                        ),
                        CsTextField(
                          controller: _commentController,
                          label: l10n.comment,
                          prefixIcon: Icon(Symbols.chat_bubble_outline, color: colors.sub),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _attachPhoto,
                          icon: Icon(Symbols.photo_camera, color: colors.sub),
                          label: Text(_photoFile != null ? l10n.photoAttached : l10n.attachPhoto),
                        ),
                        if (_photoFile != null) ...[
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(_photoFile!, height: 120, width: double.infinity, fit: BoxFit.cover),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(_error!, style: TextStyle(color: colors.error)),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.sheet,
                      border: Border(top: BorderSide(color: colors.line)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: FilledButton(
                        onPressed: _submitting ? null : _submit,
                        child: _submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(l10n.submit),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (_showSuccess) CsSuccessOverlay(message: l10n.priceSubmitted),
        ],
      ),
    );
  }
}
