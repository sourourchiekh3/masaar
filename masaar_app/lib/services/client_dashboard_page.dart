// lib/services/client_dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../core/app_colors.dart';
import '../data/dashboard_service.dart';

class ClientDashboardPage extends StatefulWidget {
  final VoidCallback? onTapWorkout;
  const ClientDashboardPage({super.key, this.onTapWorkout});

  @override
  State<ClientDashboardPage> createState() => _ClientDashboardPageState();
}

class _ClientDashboardPageState extends State<ClientDashboardPage> {
  late Future<_ScreenData> _future;

  final TextEditingController _weightCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_ScreenData> _load() async {
    final dash = await DashboardService.I.getDashboard();
    final plans = await DashboardService.I.getMyClientPlans();
    return _ScreenData(dashboard: dash, clientPlans: plans);
  }

  Future<void> _reload() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitWeight(_ScreenData data) async {
    final raw = _weightCtrl.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid weight')),
      );
      return;
    }

    // rule: change every 10 days
    final weights = data.dashboard.weightHistory;
    final DateTime? lastDate =
    weights.isNotEmpty ? weights.last.date : null;
    if (lastDate != null &&
        DateTime.now().difference(lastDate).inDays < 10) {
      final next = lastDate.add(const Duration(days: 10));
      final df = DateFormat('dd/MM');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'You can update your weight again from ${df.format(next)} (every 10 days).'),
        ),
      );
      return;
    }

    if (_saving) return;
    setState(() => _saving = true);

    try {
      await DashboardService.I
          .addMyWeight(weightKg: value, date: DateTime.now());
      _weightCtrl.clear();
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weight saved ✅')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save weight')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openWeightSheet(_ScreenData data) {
    final profile = data.dashboard.profile;
    final weights = data.dashboard.weightHistory;
    final currentWeight =
    weights.isNotEmpty ? weights.last.weightKg : (profile?.weightKg ?? 0);
    _weightCtrl.text =
    currentWeight > 0 ? currentWeight.toStringAsFixed(1) : '';

    final DateTime? last = weights.isNotEmpty ? weights.last.date : null;
    final now = DateTime.now();
    final canEdit = last == null || now.difference(last).inDays >= 10;
    final next = last == null ? null : last.add(const Duration(days: 10));
    final df = DateFormat('dd/MM');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weight',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // -------- CHART ----------
                if (weights.isNotEmpty) ...[
                  SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: Builder(
                      builder: (_) {
                        final minY = weights
                            .map((e) => e.weightKg)
                            .reduce((a, b) => a < b ? a : b) -
                            1;
                        final maxY = weights
                            .map((e) => e.weightKg)
                            .reduce((a, b) => a > b ? a : b) +
                            1;

                        return LineChart(
                          LineChartData(
                            minX: 0,
                            maxX: (weights.length - 1).toDouble(),
                            minY: minY,
                            maxY: maxY,
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                barWidth: 3,
                                color: AppColors.primary,
                                dotData: const FlDotData(show: true),
                                spots: [
                                  for (int i = 0; i < weights.length; i++)
                                    FlSpot(
                                      i.toDouble(),
                                      weights[i].weightKg,
                                    ),
                                ],
                              ),
                            ],
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  getTitlesWidget: (value, _) {
                                    final index = value.toInt();
                                    if (index < 0 ||
                                        index >= weights.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Text(
                                      DateFormat('dd/MM')
                                          .format(weights[index].date),
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 32,
                                  interval: 1,
                                ),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            gridData: const FlGridData(show: true),
                            borderData: FlBorderData(
                              show: true,
                              border: const Border.fromBorderSide(
                                BorderSide(
                                  color: Colors.black12,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else ...[
                  const Text(
                    'Add your weight to see your progress curve.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // -------- RULE TEXT ----------
                if (!canEdit && next != null)
                  Text(
                    'You will be able to update your weight again from ${df.format(next)} (every 10 days).',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight,
                    ),
                  ),
                const SizedBox(height: 12),

                // -------- INPUT + BUTTON ----------
                TextField(
                  controller: _weightCtrl,
                  enabled: canEdit && !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: 'e.g. 68.5',
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: (canEdit && !_saving)
                        ? () {
                      Navigator.of(ctx).pop();
                      _submitWeight(data);
                    }
                        : null,
                    child: _saving
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ScreenData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Error while loading',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = snapshot.data!;
        return Container(
          color: AppColors.background,
          child: RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                _buildTopHeader(),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _buildWeightCard(data),
                      const SizedBox(height: 12),
                      _buildTrainingCard(data),
                      const SizedBox(height: 12),
                      _buildCaloriesCard(data),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- "EVERY DAY" HEADER ----------

  Widget _buildTopHeader() {
    final now = DateTime.now();

    // Monday of current week
    final startOfWeek =
    now.subtract(Duration(days: now.weekday - 1));
    final days =
    List.generate(7, (i) => startOfWeek.add(Duration(days: i)));

    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16 + MediaQuery.of(context).padding.top,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EVERY DAY',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(days.length, (index) {
              final d = days[index];
              final isToday = _isSameDay(d, now);
              final dayLabel = dayLabels[d.weekday - 1];
              final dayNumber = d.day.toString();

              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dayLabel.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        color:
                        Colors.white.withOpacity(isToday ? 1 : 0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: isToday
                            ? Colors.white
                            : Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        dayNumber,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color:
                          isToday ? AppColors.primary : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---------- CARDS ----------

  Widget _dashboardCard(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildWeightCard(_ScreenData data) {
    final profile = data.dashboard.profile;
    final weights = data.dashboard.weightHistory;

    final currentWeight = weights.isNotEmpty
        ? weights.last.weightKg
        : (profile?.weightKg ?? 0);
    final startWeight =
    weights.isNotEmpty ? weights.first.weightKg : currentWeight;
    final diff = currentWeight - startWeight;

    String diffText = '';
    if (weights.length > 1 && currentWeight > 0) {
      if (diff.abs() < 0.1) {
        diffText = 'Stable since start';
      } else if (diff < 0) {
        diffText =
        '-${diff.abs().toStringAsFixed(1)} kg since start';
      } else {
        diffText =
        '+${diff.toStringAsFixed(1)} kg since start';
      }
    }

    return GestureDetector(
      onTap: () => _openWeightSheet(data),
      child: _dashboardCard(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.monitor_weight,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Weight',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currentWeight <= 0
                      ? '--'
                      : currentWeight.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 4),
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text(
                    'kg',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textLight,
                    ),
                  ),
                ),
              ],
            ),
            if (diffText.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                diffText,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => _openWeightSheet(data),
                child: const Text('Update my weight'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingCard(_ScreenData data) {
    final logs = data.dashboard.workoutLogs;
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));

    final weekLogs = logs.where((l) {
      final d = l.doneAt;
      return !d.isBefore(monday) && d.isBefore(nextMonday);
    }).toList();

    int totalSec = 0;
    final activeDays = <int>{};
    for (final l in weekLogs) {
      totalSec += l.durationSec ?? 0;
      activeDays.add(l.doneAt.weekday);
    }
    final totalMin = (totalSec / 60).round();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTapWorkout,
      child: _dashboardCard(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.timer_outlined,
                    color: AppColors.accentBlue,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Workout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$totalMin min this week',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Goal: move a bit every day',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 16),
            _buildWeekDots(activeDays, AppColors.accentBlue),
          ],
        ),
      ),
    );
  }

  Widget _buildCaloriesCard(_ScreenData data) {
    // TODO: plug real calories when available in your API.
    const calories = 0;
    final activeDays = <int>{}; // currently all off

    return _dashboardCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_fire_department_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Calories',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '$calories kcal',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Calories burned / consumed (placeholder)',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 16),
          _buildWeekDots(activeDays, AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildWeekDots(Set<int> activeWeekdays, Color activeColor) {
    // display order: Sun -> Sat
    const weekdayOrder = [7, 1, 2, 3, 4, 5, 6];
    const labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Row(
      children: List.generate(7, (index) {
        final weekday = weekdayOrder[index];
        final isActive = activeWeekdays.contains(weekday);

        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: isActive ? activeColor : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                labels[index],
                style: TextStyle(
                  fontSize: 11,
                  color: isActive
                      ? AppColors.textDark
                      : AppColors.textLight.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ---------- Utils ----------

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _ScreenData {
  final DashboardDto dashboard;
  final List<ClientPlanDto> clientPlans;

  _ScreenData({
    required this.dashboard,
    required this.clientPlans,
  });
}
