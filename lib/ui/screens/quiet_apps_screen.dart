import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_controller.dart';
import '../app/reminder_types.dart';
import '../theme/wj_theme.dart';
import '../widgets/ojo.dart';
import '../widgets/wj_widgets.dart';

enum _Filter { all, games, quiet }

const _tileGradients = [
  (Color(0xFFFF9A62), Color(0xFFF2546B)),
  (Color(0xFF56C2FF), Color(0xFF3D6BFF)),
  (Color(0xFF7AD88A), Color(0xFF24A46B)),
  (Color(0xFF8F7CFF), Color(0xFF5A3FD1)),
  (Color(0xFFFF7AA8), Color(0xFFD63C7A)),
  (Color(0xFFFFB648), Color(0xFFF0782E)),
  (Color(0xFF5FD3C6), Color(0xFF2B9AA6)),
  (Color(0xFFFFD36B), Color(0xFFF3A93A)),
];

/// Quiet Apps: Gaming Gate settings and the per-app quiet list.
class QuietAppsScreen extends StatefulWidget {
  const QuietAppsScreen({super.key});

  @override
  State<QuietAppsScreen> createState() => _QuietAppsScreenState();
}

class _QuietAppsScreenState extends State<QuietAppsScreen> {
  _Filter _filter = _Filter.all;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).models?.quietApps.refresh();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.wj;
    final gate = app.prefs.gate;
    final vm = app.models?.quietApps;
    final list = (vm?.filteredApps ?? const [])
        .where(
          (a) => switch (_filter) {
            _Filter.all => true,
            _Filter.games => a.app.isGameLikely ?? false,
            _Filter.quiet => a.isQuiet,
          },
        )
        .toList();
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            WjAppBar(
              title: 'Quiet Apps',
              subtitle: 'Gaming Gate settings',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                children: [
                  Appear(
                    slide: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        WjCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  20,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [c.tint2, c.tint],
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        const IconBadge(
                                          icon: LucideIcons.gamepad2,
                                          tone: BadgeTone.primary,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Gaming Gate',
                                                style: WjText.subhead.copyWith(
                                                  color: c.ink,
                                                ),
                                              ),
                                              Text(
                                                gate
                                                    ? 'On. I keep quiet when you are in the zone.'
                                                    : 'Off. Soft nudges can peek in anytime.',
                                                style: WjText.caption.copyWith(
                                                  color: c.ink2,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        WjToggle(
                                          on: gate,
                                          label: 'Gaming Gate',
                                          onChanged: (v) {
                                            app.prefs.update((p) => p.gate = v);
                                            app.showToast(
                                              v
                                                  ? 'Gaming Gate is on. Shh mode ready.'
                                                  : 'Gaming Gate is off.',
                                              v
                                                  ? OjoPose.sleep
                                                  : OjoPose.curious,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          child: Text.rich(
                                            TextSpan(
                                              children: const [
                                                TextSpan(
                                                  text:
                                                      'When you are gaming, watching or talking, I hold ',
                                                ),
                                                TextSpan(
                                                  text: 'soft nudges',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      ' and save them in your Queue. ',
                                                ),
                                                TextSpan(
                                                  text:
                                                      'Meds, alarms and events',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      ' still get through, gently.',
                                                ),
                                              ],
                                            ),
                                            style: WjText.caption.copyWith(
                                              color: c.ink,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Ojo(
                                          pose: OjoPose.sleep,
                                          size: 74,
                                          shadow: false,
                                          zzz: gate,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'HOW I KNOW',
                                      style: WjText.overline.copyWith(
                                        color: c.ink3,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    GridView.count(
                                      crossAxisCount: 2,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 1.5,
                                      children: [
                                        for (final r in gateReasons.values)
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: c.surface2,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Icon(
                                                  r.icon,
                                                  size: 19,
                                                  color: c.primary,
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  r.label,
                                                  style: WjText.label.copyWith(
                                                    fontSize: 14.5,
                                                    color: c.ink,
                                                  ),
                                                ),
                                                Flexible(
                                                  child: Text(
                                                    r.rule,
                                                    overflow: TextOverflow.fade,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      height: 16 / 12.5,
                                                      color: c.ink2,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            'Suppress when',
                            style: WjText.subhead.copyWith(color: c.ink),
                          ),
                        ),
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: gate ? 1 : .55,
                          child: WjCard(
                            child: CardRows(
                              children: [
                                for (final e in gateReasons.entries)
                                  WjListTile(
                                    leading: IconBadge(
                                      icon: e.value.icon,
                                      size: 40,
                                    ),
                                    title: e.value.label,
                                    subtitle: e.value.rule,
                                    trailing: WjToggle(
                                      on: app.prefs.suppress[e.key]!,
                                      label: 'Suppress during ${e.value.label}',
                                      onChanged: (v) =>
                                          app.prefs.setSuppress(e.key, v),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  'Installed apps',
                                  style: WjText.subhead.copyWith(color: c.ink),
                                ),
                              ),
                              Text(
                                '${vm?.selectedCount ?? 0} quiet',
                                style: WjText.caption.copyWith(color: c.ink2),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: c.soft,
                            border: Border.all(color: c.line),
                          ),
                          child: Row(
                            children: [
                              Icon(LucideIcons.search, size: 20, color: c.ink3),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _search,
                                  onChanged: (v) => vm?.setSearchQuery(v),
                                  style: WjText.body.copyWith(color: c.ink),
                                  decoration: InputDecoration.collapsed(
                                    hintText: 'Search apps',
                                    hintStyle: WjText.body.copyWith(
                                      color: c.ink3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            WjChip(
                              label: 'All',
                              selected: _filter == _Filter.all,
                              onTap: () =>
                                  setState(() => _filter = _Filter.all),
                            ),
                            const SizedBox(width: 8),
                            WjChip(
                              label: 'Games',
                              selected: _filter == _Filter.games,
                              onTap: () =>
                                  setState(() => _filter = _Filter.games),
                            ),
                            const SizedBox(width: 8),
                            WjChip(
                              label: 'Quiet',
                              selected: _filter == _Filter.quiet,
                              onTap: () =>
                                  setState(() => _filter = _Filter.quiet),
                            ),
                            const Spacer(),
                            if ((vm?.likelyGameCount ?? 0) > 0)
                              WjButton(
                                label: 'Add games',
                                size: WjButtonSize.sm,
                                variant: WjButtonVariant.ghost,
                                onPressed: () async {
                                  final n = await vm!.addAllLikelyGames();
                                  app.showToast(
                                    n == 0
                                        ? 'Games are already quiet.'
                                        : 'Added $n game${n == 1 ? '' : 's'}. Shh!',
                                    OjoPose.sleep,
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        WjCard(
                          child:
                              vm == null || vm.isLoading && vm.allApps.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: c.primary,
                                    ),
                                  ),
                                )
                              : list.isEmpty
                              ? const EmptyState(
                                  title: 'No apps match',
                                  body:
                                      'Try another name. OJO is dozing while you look.',
                                )
                              : CardRows(
                                  children: [
                                    for (final a in list)
                                      WjListTile(
                                        leading: _AppTile(
                                          name: a.app.label,
                                          package: a.app.packageName,
                                        ),
                                        title: a.app.label,
                                        subtitle: [
                                          if (a.app.isGameLikely ?? false)
                                            'Game'
                                          else
                                            'App',
                                          if (a.isQuiet) 'Quiet',
                                        ].join(' · '),
                                        trailing: WjToggle(
                                          on: a.isQuiet,
                                          label: '${a.app.label} quiet',
                                          onChanged: (_) => vm.toggleApp(a.app),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.shieldCheck,
                              size: 14,
                              color: c.ink3,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'App detection happens on your device only.',
                              style: WjText.caption.copyWith(color: c.ink3),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile({required this.name, required this.package});
  final String name, package;

  @override
  Widget build(BuildContext context) {
    final g = _tileGradients[package.hashCode.abs() % _tileGradients.length];
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [g.$1, g.$2],
        ),
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: const TextStyle(
          fontFamily: WjFonts.display,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
    );
  }
}
