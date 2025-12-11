import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/repos/users_repo.dart';

class UserDetailsPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const UserDetailsPage({super.key, required this.user});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _repo = UsersRepo();
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _details;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final id = widget.user['id'] as String;
      final json = await _repo.details(id);
      setState(() {
        _details = json;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Map<String, dynamic>? _mapOrNull(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return null;
  }

  List<String> _stringList(dynamic v) {
    if (v is List) return v.map((e) => e.toString()).toList();
    return const [];
  }

  String? _dateOnly(dynamic v) {
    if (v == null) return null;
    final s = v.toString();
    return s.length >= 10 ? s.substring(0, 10) : s;
  }

  @override
  Widget build(BuildContext context) {
    final fullName = (widget.user['fullName'] ?? '') as String;
    final email = (widget.user['email'] ?? '') as String;

    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(
            title: Text(fullName.isNotEmpty ? fullName : email),
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(child: Text(_error!))
              : _buildBody(context),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    final user = (_details?['user'] ?? widget.user) as Map<String, dynamic>;
    final profile = _details?['profile'] as Map<String, dynamic>?;
    final sub = _details?['subscription'] as Map<String, dynamic>?;

    final role = (user['role'] ?? '') as String;
    final email = (user['email'] ?? '') as String;
    final fullName = (user['fullName'] ?? '') as String;

    final answers = _mapOrNull(profile?['answers']);
    final bodyInfo = _mapOrNull(answers?['body_info']);
    final health = _mapOrNull(answers?['health']);
    final paywall = _mapOrNull(answers?['paywall']);
    final weeklyGoalAns = _mapOrNull(answers?['weekly_goal']);

    final goal = answers?['goal']?.toString();
    final zones = _stringList(answers?['zones']);
    final motivations = _stringList(answers?['motivations']);

    final gender = profile?['gender']?.toString();
    final fitnessLevel =
    (profile?['fitnessLevel'] ?? answers?['fitness_level'])?.toString();
    final activityLevel =
    (profile?['activityLevel'] ?? answers?['activity_level'])?.toString();

    final height = profile?['heightCm'] ?? bodyInfo?['height_cm']; // cm
    final weight = profile?['weightKg'] ?? bodyInfo?['weight_kg']; // kg
    final targetWeight = bodyInfo?['target_weight_kg'];
    final weeklySessions =
        profile?['weeklyGoal'] ?? weeklyGoalAns?['days_per_week'];

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // CLIENT
            _sectionCard(
              context,
              title: S.t('client'),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    child: Text(
                      (fullName.isNotEmpty ? fullName[0] : email[0])
                          .toUpperCase(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName.isNotEmpty ? fullName : email,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(email),
                        const SizedBox(height: 4),
                        Text(
                          '${S.t('role')}: $role',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .secondary
                                .withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // PROFILE / BODY
            _sectionCard(
              context,
              title: S.t('profile'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow(S.t('gender'), gender),
                  _infoRow(S.t('fitness_level'), fitnessLevel),
                  _infoRow(S.t('activity_level'), activityLevel),
                  _infoRow(
                    S.t('height'),
                    height != null ? '$height cm' : null,
                  ),
                  _infoRow(
                    S.t('weight'),
                    weight != null ? '$weight kg' : null,
                  ),
                  _infoRow(
                    S.t('target_weight'),
                    targetWeight != null ? '$targetWeight kg' : null,
                  ),
                  _infoRow(
                    S.t('sessions_per_week'),
                    weeklySessions != null ? '$weeklySessions' : null,
                  ),
                  const SizedBox(height: 8),
                  if (bodyInfo != null) ...[
                    const Divider(),
                    _infoRow(
                      S.t('birthdate'),
                      _dateOnly(bodyInfo['dob']),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // GOALS
            if (goal != null ||
                zones.isNotEmpty ||
                motivations.isNotEmpty ||
                weeklyGoalAns != null)
              _sectionCard(
                context,
                title: S.t('goals'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(S.t('main_goal'), goal),
                    if (zones.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        S.t('target_zones'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: -8,
                        children: zones
                            .map(
                              (z) => Chip(
                            label: Text(z),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                            .toList(),
                      ),
                    ],
                    if (motivations.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        S.t('motivations'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: -8,
                        children: motivations
                            .map(
                              (m) => Chip(
                            label: Text(m),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                            .toList(),
                      ),
                    ],
                    if (weeklyGoalAns != null) ...[
                      const SizedBox(height: 12),
                      _infoRow(
                        S.t('days_per_week'),
                        weeklyGoalAns['days_per_week']?.toString(),
                      ),
                      _infoRow(
                        S.t('start_of_week'),
                        weeklyGoalAns['start_of_week']?.toString(),
                      ),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // HEALTH
            if (health != null)
              _sectionCard(
                context,
                title: S.t('health'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(
                      S.t('injuries'),
                      health['has_injuries'] == true
                          ? _stringList(health['injuries']).join(', ')
                          : S.t('none'),
                    ),
                    _infoRow(
                      S.t('allergies'),
                      health['has_allergies'] == true
                          ? _stringList(health['allergies']).join(', ')
                          : S.t('none'),
                    ),
                    _infoRow(
                      S.t('chronic_conditions'),
                      health['has_chronic_conditions'] == true
                          ? _stringList(health['chronic_conditions'])
                          .join(', ')
                          : S.t('none'),
                    ),
                    _infoRow(
                      S.t('pregnancy'),
                      health['pregnant'] == true
                          ? S.t('yes')
                          : health['pregnant'] == false
                          ? S.t('no')
                          : null,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // PAYWALL / BILLING
            if (paywall != null)
              _sectionCard(
                context,
                title: S.t('subscription_paywall'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(
                      S.t('subscription_plan'),
                      paywall['plan']?.toString(),
                    ),
                    _infoRow(
                      S.t('payment_method'),
                      paywall['method']?.toString(),
                    ),
                    _infoRow(
                      S.t('whatsapp_contact'),
                      paywall['allow_whatsapp'] == true
                          ? '${S.t('allowed')} (${paywall['whatsapp_number'] ?? ''})'
                          : S.t('not_allowed'),
                    ),
                    _infoRow(
                      S.t('free_consult_used'),
                      paywall['free_consult_used'] == true
                          ? S.t('yes')
                          : S.t('no'),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // SUBSCRIPTION STATUS
            if (sub != null)
              _sectionCard(
                context,
                title: S.t('subscription'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(
                      S.t('subscription_status'),
                      sub['status']?.toString(),
                    ),
                    _infoRow(
                      S.t('days_left_label'),
                      sub['daysLeft']?.toString(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(BuildContext context,
      {required String title, required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
