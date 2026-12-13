import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_scroll_view.dart';
import '../widgets/pps_widgets.dart';

/// Screen 10: Settings & Local Child Profiles.
/// Includes sound controls, volume slider, optional phonics toggle, multi-profile
/// switcher (no personal info/accounts), and confirmation-guarded reset.
class SettingsScreen extends StatelessWidget {
  final AppStateController state;

  const SettingsScreen({super.key, required this.state});

  static const List<String> _avatars = ['🦉', '🦁', '🐼', '🐰', '🦊', '🦋'];

  void _showAddProfileDialog(BuildContext context) {
    final controller = TextEditingController();
    String selectedAvatar = _avatars.first;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text(
                'Add Child Profile',
                style: TextStyle(fontWeight: FontWeight.w800, color: PpsTheme.maroon),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    maxLength: 18,
                    decoration: const InputDecoration(
                      labelText: 'First Name or Nickname',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: _avatars.map((emoji) {
                      final active = emoji == selectedAvatar;
                      return GestureDetector(
                        onTap: () => setLocal(() => selectedAvatar = emoji),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: active ? PpsTheme.goldSoft : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: active ? PpsTheme.maroon : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Text(emoji, style: const TextStyle(fontSize: 26)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PpsTheme.maroon,
                    foregroundColor: PpsTheme.goldBright,
                  ),
                  onPressed: () {
                    state.addProfile(
                      name: controller.text,
                      avatarEmoji: selectedAvatar,
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Reset Progress?',
          style: TextStyle(fontWeight: FontWeight.w800, color: PpsTheme.maroon),
        ),
        content: Text(
          'Reset all stars, badges, and letter progress for "${state.activeProfile.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              state.resetActiveProfileProgress();
              Navigator.pop(ctx);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final settings = state.settings;
        final active = state.activeProfile;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings & Profiles')),
          body: SafeArea(
            child: PpsScrollShell(
              builder: (context, scrollController) => ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                // Audio Settings Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Audio & Learning',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: PpsTheme.maroon,
                          ),
                        ),
                        SwitchListTile(
                          title: const Text('Voice & Sound'),
                          subtitle: const Text('Spoken letter names and encouragement'),
                          value: settings.soundEnabled,
                          activeThumbColor: PpsTheme.maroon,
                          onChanged: (v) => state.updateSettings(soundEnabled: v),
                        ),
                        SwitchListTile(
                          title: const Text('Sound Effects'),
                          subtitle: const Text('Gentle pops and chimes'),
                          value: settings.sfxEnabled,
                          activeThumbColor: PpsTheme.maroon,
                          onChanged: settings.soundEnabled
                              ? (v) => state.updateSettings(sfxEnabled: v)
                              : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              const Icon(Icons.volume_down_rounded, color: PpsTheme.maroon),
                              Expanded(
                                child: Slider(
                                  value: settings.volume,
                                  activeColor: PpsTheme.maroon,
                                  onChanged: settings.soundEnabled
                                      ? (v) => state.updateSettings(volume: v)
                                      : null,
                                ),
                              ),
                              const Icon(Icons.volume_up_rounded, color: PpsTheme.maroon),
                            ],
                          ),
                        ),
                        SwitchListTile(
                          title: const Text('Extra Phonics Hint'),
                          subtitle: const Text(
                            'Optional letter sound after letter name when tapping a letter',
                          ),
                          value: settings.phonicsHintEnabled,
                          activeThumbColor: PpsTheme.maroon,
                          onChanged: (v) => state.updateSettings(phonicsHintEnabled: v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Local Child Profiles
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Local Child Profiles',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: PpsTheme.maroon,
                              ),
                            ),
                            if (state.profiles.length < 6)
                              TextButton.icon(
                                onPressed: () => _showAddProfileDialog(context),
                                icon: const Icon(Icons.add_circle_rounded),
                                label: const Text('Add'),
                              ),
                          ],
                        ),
                        const Text(
                          'Stored offline on this device only. No accounts required.',
                          style: TextStyle(fontSize: 12, color: PpsTheme.mutedInk),
                        ),
                        const SizedBox(height: 8),
                        for (final p in state.profiles)
                          ListTile(
                            leading: Text(p.avatarEmoji, style: const TextStyle(fontSize: 28)),
                            title: Text(
                              p.name,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text('${p.recognisedCount}/26 letters · ${p.totalStars} stars'),
                            trailing: p.id == active.id
                                ? const Icon(Icons.check_circle_rounded, color: PpsTheme.mint)
                                : state.profiles.length > 1
                                    ? IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded,
                                            color: Colors.red),
                                        onPressed: () => state.deleteProfile(p.id),
                                      )
                                    : null,
                            onTap: () => state.selectProfile(p.id),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Parent Reset Control
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  child: ListTile(
                    leading: const Icon(Icons.restart_alt_rounded, color: Colors.red),
                    title: const Text(
                      'Reset Current Profile Progress',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text('Clears stars & progress for ${active.name}'),
                    onTap: () => _confirmReset(context),
                  ),
                ),
                const SizedBox(height: 18),

                // Prism Premier School Branding Footer
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: PpsTheme.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: PpsTheme.gold, width: 2),
                  ),
                  child: const Row(
                    children: [
                      PpsLogoWidget(size: 60),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Prism Premier School (PPS)',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: PpsTheme.maroon,
                              ),
                            ),
                            Text(
                              'Tank, Khyber Pakhtunkhwa, Pakistan',
                              style: TextStyle(fontSize: 12, color: PpsTheme.mutedInk),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Revealing Every Child's Spectrum of Excellence",
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: PpsTheme.ink,
                              ),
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
          ),
        );
      },
    );
  }
}
