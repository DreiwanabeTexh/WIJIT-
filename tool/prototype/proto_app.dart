// PROTOTYPE ONLY (tool/prototype/). A clickable REFERENCE so the team can see how WIJIT
// should look and behave. Placeholder data, a stand-in brain, no database. The real
// screens are Assets 1's, the real brain is Dev 2's, the real data is Dev 3's.
//
// Real parts used: the overlay bubble, the permission flow and the background service switch.
import 'package:flutter/material.dart';
import 'package:wijit/platform/context_gate.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/ui/onboarding/permission_screens.dart';
import 'package:wijit/ui/onboarding/permission_view_model.dart';

import 'proto_brain.dart';
import 'sample_data.dart';

class PrototypeApp extends StatelessWidget {
  const PrototypeApp({super.key, this.gate});

  final ContextGate? gate;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WIJIT prototype',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: _Shell(gate: gate),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({this.gate});

  final ContextGate? gate;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> with WidgetsBindingObserver {
  late final ContextGate _gate;
  late final ProtoBrain _brain;
  late final PermissionViewModel _permissions;
  var _tab = 0;
  var _background = false;

  @override
  void initState() {
    super.initState();
    _gate = widget.gate ?? MethodChannelContextGate();
    _brain = ProtoBrain(_gate);
    _permissions = PermissionViewModel(_gate)..refresh();
    _refreshBackground();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _brain.dispose();
    _permissions.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _permissions.onResumed();
      _refreshBackground();
    }
  }

  Future<void> _refreshBackground() async {
    final running = await _gate.isBackgroundRunning();
    if (mounted) setState(() => _background = running);
  }

  Future<void> _setBackground(bool on) async {
    try {
      if (on) {
        await _gate.startBackground();
      } else {
        await _gate.stopBackground();
      }
      if (mounted) setState(() => _background = on);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not change background mode.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_brain, _permissions]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('WIJIT'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(26),
              child: Container(
                width: double.infinity,
                color: Colors.amber.shade200,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: const Text(
                  'REFERENCE PROTOTYPE · placeholder data · not the real UI',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              _HomeTab(brain: _brain),
              const _ListsTab(),
              _HeldTab(brain: _brain),
              _SettingsTab(
                brain: _brain,
                permissions: _permissions,
                background: _background,
                onBackground: _setBackground,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.home_outlined), label: 'Home'),
              const NavigationDestination(
                  icon: Icon(Icons.checklist_outlined), label: 'Lists'),
              NavigationDestination(
                icon: Badge(
                  label: Text('${_brain.held.length}'),
                  isLabelVisible: _brain.held.isNotEmpty,
                  child: const Icon(Icons.hourglass_top_outlined),
                ),
                label: 'Held back',
              ),
              const NavigationDestination(
                  icon: Icon(Icons.settings_outlined), label: 'Settings'),
            ],
          ),
        );
      },
    );
  }
}

/// Placeholder for OJO's art: a purple blob with two eyes.
class _OjoFace extends StatelessWidget {
  const _OjoFace({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    Widget eye() => Container(
          width: size * 0.22,
          height: size * 0.28,
          decoration: const BoxDecoration(
              color: Colors.white, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Container(
            width: size * 0.1,
            height: size * 0.1,
            decoration: const BoxDecoration(
                color: Colors.black87, shape: BoxShape.circle),
          ),
        );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade300,
        shape: BoxShape.circle,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [eye(), SizedBox(width: size * 0.12), eye()],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.brain});

  final ProtoBrain brain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const _OjoFace(size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('OJO', style: theme.textTheme.titleMedium),
                      Text(brain.gameMode
                          ? 'Shh, you are gaming. I will wait.'
                          : 'Hi! Had some water lately?'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Quick reminders (tap one to try it)',
            style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        // Graded hierarchy: Container -> Row -> Columns -> (Icon, Container -> Text)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _Pillar(
                icon: Icons.water_drop_outlined,
                label: 'Water',
                onTap: () => brain.nudge(const DemoNudge(
                    'water', 'Had some water lately?', NudgeKind.soft)),
              ),
              _Pillar(
                icon: Icons.self_improvement,
                label: 'Stretch',
                onTap: () => brain.nudge(const DemoNudge(
                    'stretch', 'Time to stand up and stretch!', NudgeKind.soft)),
              ),
              _Pillar(
                icon: Icons.medication_outlined,
                label: 'Meds',
                onTap: () => brain.nudge(const DemoNudge(
                    'meds', 'Time for your vitamin C.', NudgeKind.hard)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Coming up', style: theme.textTheme.titleSmall),
        for (final i in comingUp)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(i.icon),
            title: Text(i.title),
            subtitle: Text(i.subtitle),
          ),
        const SizedBox(height: 12),
        Text('What OJO just did', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Card(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: brain.log.isEmpty
                ? const Text('Nothing yet. Tap Water, Stretch or Meds above.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final l in brain.log.take(6))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text('• $l',
                              style: theme.textTheme.bodySmall),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _Pillar extends StatelessWidget {
  const _Pillar({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, size: 30),
            Container(
              padding: const EdgeInsets.only(top: 6),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListsTab extends StatelessWidget {
  const _ListsTab();

  @override
  Widget build(BuildContext context) {
    Widget list(List<Item> items) => ListView(
          children: [
            for (final i in items)
              ListTile(
                leading: Icon(i.icon),
                title: Text(i.title),
                subtitle: Text(i.subtitle),
                trailing: const Icon(Icons.chevron_right),
              ),
          ],
        );
    return DefaultTabController(
      length: 5,
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Notes'),
              Tab(text: 'Alarm'),
              Tab(text: 'Timer'),
              Tab(text: 'Meds'),
              Tab(text: 'Events'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                list(notes),
                list(alarms),
                list(timers),
                list(meds),
                list(events),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeldTab extends StatelessWidget {
  const _HeldTab({required this.brain});

  final ProtoBrain brain;

  @override
  Widget build(BuildContext context) {
    if (brain.held.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nothing held back.\n\nTurn on Game mode in Settings, then tap Water '
            'or Stretch on Home. OJO will keep quiet and park the nudge here, '
            'then show it when the game ends.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          brain.gameMode
              ? 'Waiting for the game to end:'
              : 'These will show now:',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final n in brain.held)
          ListTile(
            leading: const Icon(Icons.hourglass_top_outlined),
            title: Text(n.text),
            subtitle: const Text('soft nudge · held while gaming'),
          ),
      ],
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab({
    required this.brain,
    required this.permissions,
    required this.background,
    required this.onBackground,
  });

  final ProtoBrain brain;
  final PermissionViewModel permissions;
  final bool background;
  final ValueChanged<bool> onBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text('Try it', style: theme.textTheme.titleSmall),
        ),
        SwitchListTile(
          title: const Text('Game mode (demo)'),
          subtitle: const Text(
            'Pretend a game is open. Soft nudges are held back; medicine '
            'reminders still show. (The real app detects games itself.)',
          ),
          value: brain.gameMode,
          onChanged: brain.setGameMode,
        ),
        SwitchListTile(
          title: const Text('Keep OJO running in the background'),
          subtitle: const Text(
            'So OJO can still peek in after you close the app. A small '
            'notification shows while it is on.',
          ),
          value: background,
          onChanged: onBackground,
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('Permissions', style: theme.textTheme.titleSmall),
        ),
        PermissionsSection(viewModel: permissions),
      ],
    );
  }
}
