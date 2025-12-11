import 'package:flutter/material.dart';
import 'package:masar_admin/features/users/user_details_page.dart';
import '../../core/lang.dart';
import '../../data/repos/users_repo.dart';
import 'assign_plan_page.dart';

class UsersPage extends StatefulWidget {
  final UsersFilter initialFilter;
  const UsersPage({super.key, this.initialFilter = UsersFilter.all});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _repo = UsersRepo();
  late UsersFilter _filter;

  bool _loading = true;
  List<Map<String, dynamic>> _rows = [];

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _rows = await _repo.list(filter: _filter);
    setState(() => _loading = false);
  }

  Color _badgeColor(String s) {
    switch (s) {
      case 'active':
        return Colors.green;
      case 'unpaid':
        return Colors.orange;
      case 'expired':
        return Colors.red;
      case 'none':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'active':
        return S.t('sub_active');
      case 'unpaid':
        return S.t('sub_unpaid');
      case 'expired':
        return S.t('sub_expired');
      case 'none':
        return S.t('sub_none');
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(title: Text(S.t('users_title'))),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(S.t('all')),
                      selected: _filter == UsersFilter.all,
                      onSelected: (v) {
                        if (!v) return;
                        setState(() => _filter = UsersFilter.all);
                        _load();
                      },
                    ),
                    ChoiceChip(
                      label: Text(S.t('paid')),
                      selected: _filter == UsersFilter.paid,
                      onSelected: (v) {
                        if (!v) return;
                        setState(() => _filter = UsersFilter.paid);
                        _load();
                      },
                    ),
                    ChoiceChip(
                      label: Text(S.t('unpaid')),
                      selected: _filter == UsersFilter.unpaid,
                      onSelected: (v) {
                        if (!v) return;
                        setState(() => _filter = UsersFilter.unpaid);
                        _load();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _rows.isEmpty
                    ? Center(child: Text(S.t('empty_list')))
                    : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _rows.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final r = _rows[i];
                      final fullName =
                      (r['fullName'] ?? '') as String;
                      final email =
                      (r['email'] ?? '') as String;
                      final status =
                      (r['sub_status'] ?? 'none') as String;
                      final daysLeft =
                      (r['days_left'] ?? 0) as int;

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              (fullName.isNotEmpty
                                  ? fullName[0]
                                  : (email.isNotEmpty
                                  ? email[0]
                                  : '?'))
                                  .toUpperCase(),
                            ),
                          ),
                          title: Text(
                            fullName.isNotEmpty
                                ? fullName
                                : email,
                          ),
                          subtitle: Text(
                            email,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets
                                    .symmetric(
                                    horizontal: 10,
                                    vertical: 6),
                                decoration: BoxDecoration(
                                  color: _badgeColor(
                                      status)
                                      .withAlpha(
                                      (0.12 *
                                          255)
                                          .round()),
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      999),
                                ),
                                child: Text(
                                  _statusLabel(status),
                                  style: TextStyle(
                                    color: _badgeColor(
                                        status),
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.tonal(
                                onPressed: status ==
                                    'active'
                                    ? () async {
                                  final ok = await Navigator.of(
                                      context)
                                      .push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AssignPlanPage(
                                              user:
                                              r),
                                    ),
                                  );
                                  if (ok == true)
                                    _load();
                                }
                                    : null,
                                child: Text(
                                  S.t('assign_btn'),
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    UserDetailsPage(
                                        user: r),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
