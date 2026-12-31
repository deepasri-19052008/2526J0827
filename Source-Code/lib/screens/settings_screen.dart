import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.soundEnabled,
    required this.soundVolume,
    required this.errorMessage,
    required this.onThemeModeChanged,
    required this.onNotificationsChanged,
    required this.onSoundChanged,
    required this.onSoundVolumeChanged,
  });

  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final double soundVolume;
  final String? errorMessage;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<double> onSoundVolumeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      key: const ValueKey('settings-screen'),
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              key: const ValueKey('settings-content'),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Make Wordiva yours',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose how the app looks and how learning reminders and speech work.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: colors.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        errorMessage!,
                        key: const ValueKey('settings-error'),
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Appearance',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose a theme',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<ThemeMode>(
                          key: const ValueKey('settings-theme-selector'),
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.settings_brightness_rounded),
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (selection) =>
                              onThemeModeChanged(selection.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Notifications',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Card(
                  child: SwitchListTile(
                    key: const ValueKey('settings-notifications-toggle'),
                    value: notificationsEnabled,
                    onChanged: onNotificationsChanged,
                    secondary: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Learning reminders'),
                    subtitle: const Text(
                      'Allow reminders for daily words and learning challenges.',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Sound',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const ValueKey('settings-sound-toggle'),
                        value: soundEnabled,
                        onChanged: onSoundChanged,
                        secondary: const Icon(Icons.volume_up_rounded),
                        title: const Text('Pronunciation audio'),
                        subtitle: const Text(
                          'Enable spoken vocabulary pronunciations.',
                        ),
                      ),
                      ListTile(
                        title: const Text('Speech volume'),
                        subtitle: Slider(
                          key: const ValueKey('settings-sound-volume'),
                          value: soundVolume.clamp(0, 1),
                          divisions: 10,
                          label: '${(soundVolume * 100).round()}%',
                          onChanged: soundEnabled
                              ? onSoundVolumeChanged
                              : null,
                        ),
                        trailing: Text('${(soundVolume * 100).round()}%'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
