import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/perf/perf_tracker.dart';
import '../../../l10n/app_localizations.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String? _carId;
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _chartData = [];
  bool _loading = true;
  String _period = 'month';

  @override
  void initState() {
    super.initState();
    PerfTracker.mark('statistics_open');
    _init();
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    try {
      final carsResp = await ref.read(dioProvider).get('/cars');
      final cars = (carsResp.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
      if (cars.isEmpty) {
        setState(() => _loading = false);
        PerfTracker.complete('statistics_open');
        return;
      }
      _carId = cars.firstWhere((c) => c['isActive'] == true, orElse: () => cars.first)['id'] as String;
      await _loadStats();
    } catch (_) {
      setState(() => _loading = false);
      PerfTracker.complete('statistics_open');
    }
  }

  Future<void> _loadStats() async {
    if (_carId == null) return;
    setState(() => _loading = true);
    try {
      final statsResp = await ref.read(dioProvider).get('/cars/$_carId/statistics', queryParameters: {'period': _period});
      final chartResp = await ref.read(dioProvider).get('/cars/$_carId/statistics/chart', queryParameters: {'type': 'expenses'});
      setState(() {
        _stats = statsResp.data as Map<String, dynamic>;
        _chartData = (chartResp.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        _loading = false;
      });
      PerfTracker.complete('statistics_open');
    } catch (_) {
      setState(() => _loading = false);
      PerfTracker.complete('statistics_open');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CsScreenScaffold(
      body: Column(
        children: [
          CsBackHeader(
            title: l10n.statistics,
            actions: [
              PopupMenuButton<String>(
                initialValue: _period,
                onSelected: (v) {
                  _period = v;
                  _loadStats();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'month', child: Text('Month')),
                  const PopupMenuItem(value: 'year', child: Text('Year')),
                ],
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _stats == null
                    ? Center(child: Text(l10n.noCars))
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _StatCard(label: l10n.totalSpent, value: '${_stats!['totalSpent']} AMD'),
                          _StatCard(label: l10n.refuelCount, value: '${_stats!['refuelCount']}'),
                          _StatCard(label: l10n.totalDistance, value: '${_stats!['totalDistance']} km'),
                          _StatCard(label: l10n.avgConsumption, value: '${(_stats!['avgConsumption'] as num).toStringAsFixed(2)} L/100km'),
                          _StatCard(label: l10n.costPerKm, value: '${(_stats!['avgCostPerKm'] as num).toStringAsFixed(2)} AMD'),
                          const SizedBox(height: 24),
                          Text(l10n.expensesChart, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 200,
                            child: _chartData.isEmpty
                                ? Center(child: Text(l10n.noEntries))
                                : LineChart(
                                    LineChartData(
                                      lineBarsData: [
                                        LineChartBarData(
                                          spots: _chartData.asMap().entries.map((e) {
                                            return FlSpot(e.key.toDouble(), (e.value['value'] as num).toDouble());
                                          }).toList(),
                                          isCurved: true,
                                          dotData: const FlDotData(show: false),
                                          color: CarSpaceColors.of(context).primary,
                                        ),
                                      ],
                                      titlesData: const FlTitlesData(show: false),
                                      gridData: const FlGridData(show: false),
                                      borderData: FlBorderData(show: false),
                                    ),
                                  ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
