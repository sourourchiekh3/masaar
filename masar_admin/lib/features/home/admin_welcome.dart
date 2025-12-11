import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/lang.dart';
import '../../data/repos/users_repo.dart';
import '../plans/plans_page.dart';
import '../catalog/catalog_page.dart';
import '../users/users_page.dart';
import '../settings/settings_page.dart';
import '../invites/invites_page.dart';

class AdminWelcomePage extends StatelessWidget {
  const AdminWelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Écoute les changements de langue pour rebuild toute la page
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.only(
                      top: 56, left: 20, right: 20, bottom: 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.gradientFrom, AppColors.gradientTo],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Align(alignment: Alignment.topRight, child: _LangSwitch()),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/logo.png',
                          height: 72,
                          width: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 72,
                            width: 72,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text('Logo',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        S.t('app_name'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        S.t('board_sub'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.15),
                          borderRadius: BorderRadius.circular(999),
                          border:
                          Border.all(color: Colors.white.withOpacity(.25)),
                        ),
                        child: Text(
                          S.t('welcome_hint'),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  delegate: SliverChildListDelegate.fixed([
                    _QuickCard(
                      title: S.t('catalog_title'),
                      subtitle: S.t('catalog_sub'),
                      icon: Icons.dashboard_customize_rounded,
                      color: AppColors.primary,
                      onTap: (ctx) => _goto(ctx, const CatalogPage()),
                    ),
                    _QuickCard(
                      title: S.t('plans_title'),
                      subtitle: S.t('plans_sub'),
                      icon: Icons.view_week_rounded,
                      color: AppColors.accentBlue,
                      onTap: (ctx) => _goto(ctx, const PlansPage()),
                    ),
                    _QuickCard(
                      title: S.t('assign_title'),
                      subtitle: S.t('assign_sub'),
                      icon: Icons.assignment_ind_rounded,
                      color: AppColors.success,
                      onTap: (ctx) =>
                          _goto(ctx, const UsersPage(initialFilter: UsersFilter.paid)),
                    ),

                    _QuickCard(
                      title: S.t('users_title'),
                      subtitle: S.t('users_sub'),
                      icon: Icons.people_alt_rounded,
                      color: AppColors.textLight,
                      onTap: (ctx) => _goto(ctx, const UsersPage()), // ← ici
                    ),

                    _QuickCard(
                      title: S.t('invites_title'),
                      subtitle: S.t('invites_sub'),
                      icon: Icons.verified_user_rounded,
                      color: AppColors.textDark,
                      onTap: (ctx) => _goto(ctx, const InvitesPage()),
                    ),
                    _QuickCard(
                      title: S.t('settings_title'),
                      subtitle: S.t('settings_sub'),
                      icon: Icons.tune_rounded,
                      color: const Color(0xFF4B5563),
                      onTap: (ctx) => _goto(ctx, const SettingsPage()),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _goto(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _LangSwitch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, lang, __) {
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.18),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(.25)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _pill('AR', lang == Lang.ar, () => AppLang.set(Lang.ar)),
            const SizedBox(width: 6),
            _pill('EN', lang == Lang.en, () => AppLang.set(Lang.en)),
          ]),
        );
      },
    );
  }

  Widget _pill(String label, bool active, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final void Function(BuildContext) onTap;

  const _QuickCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => onTap(context),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const Spacer(),
              Text(
                title,
                style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaffoldPlaceholder extends StatelessWidget {
  final String titleKey;
  const _ScaffoldPlaceholder({required this.titleKey, super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(title: Text(S.t(titleKey))),
          body: Center(child: Text(S.t('coming_soon'))),
        );
      },
    );
  }
}
