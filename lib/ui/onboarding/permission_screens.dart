import 'package:flutter/material.dart';

import 'permission_view_model.dart';

/// Plain-language text for each permission. Assets 1 may restyle the widgets;
/// keep the meaning (what it is for, what happens if the user refuses).
class _Info {
  const _Info(this.title, this.reason, this.ifRefused);
  final String title;
  final String reason;
  final String ifRefused;
}

const _info = {
  AppPermission.overlay: _Info(
    'Display over other apps',
    'OJO is a small buddy that peeks in from the corner of your screen while '
        'you use other apps. Android needs your OK for this. OJO never reads '
        'what is on your screen.',
    'Without it, OJO cannot appear. Everything else in WIJIT still works.',
  ),
  AppPermission.usageAccess: _Info(
    'Usage access',
    'So OJO can tell which app is open and stay quiet while you play a game '
        'or watch a video. This is checked on your phone only; nothing is '
        'saved or sent anywhere.',
    'Without it, OJO cannot tell when you are gaming, so it may pop up at a '
        'bad time. Everything else still works.',
  ),
  AppPermission.notifications: _Info(
    'Notifications',
    'When you turn on background mode, Android shows a small notification so '
        'you always know OJO is running and can switch it off. It is only '
        'that one notification.',
    'Without it, background mode still works but the notice is hidden. '
        'Everything else still works.',
  ),
};

/// The two permissions with their state. Opening it requests nothing; the user
/// taps one, reads the explanation, and only "Continue" opens system settings.
class PermissionsSection extends StatelessWidget {
  const PermissionsSection({super.key, required this.viewModel});

  final PermissionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final explaining = viewModel.explaining;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PermissionTile(
              permission: AppPermission.overlay,
              granted: viewModel.overlayGranted,
              onTap: () => viewModel.explain(AppPermission.overlay),
            ),
            _PermissionTile(
              permission: AppPermission.usageAccess,
              granted: viewModel.usageGranted,
              onTap: () => viewModel.explain(AppPermission.usageAccess),
            ),
            _PermissionTile(
              permission: AppPermission.notifications,
              granted: viewModel.notificationsGranted,
              onTap: () => viewModel.explain(AppPermission.notifications),
            ),
            if (viewModel.requestFailed)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Could not open Android settings. You can grant it later '
                  'in Settings > Apps > WIJIT.',
                ),
              ),
            if (explaining != null)
              PermissionExplanationCard(
                permission: explaining,
                onContinue: viewModel.confirm,
                onNotNow: viewModel.decline,
              ),
          ],
        );
      },
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.permission,
    required this.granted,
    required this.onTap,
  });

  final AppPermission permission;
  final bool granted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(granted ? Icons.check_circle : Icons.radio_button_unchecked),
      title: Text(_info[permission]!.title),
      subtitle: Text(granted ? 'Granted' : 'Not granted'),
      onTap: granted ? null : onTap,
    );
  }
}

/// The explanation shown BEFORE anything is requested.
class PermissionExplanationCard extends StatelessWidget {
  const PermissionExplanationCard({
    super.key,
    required this.permission,
    required this.onContinue,
    required this.onNotNow,
  });

  final AppPermission permission;
  final VoidCallback onContinue;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final info = _info[permission]!;
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(info.reason),
            const SizedBox(height: 8),
            Text(info.ifRefused,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onNotNow, child: const Text('Not now')),
                FilledButton(
                    onPressed: onContinue, child: const Text('Continue')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
