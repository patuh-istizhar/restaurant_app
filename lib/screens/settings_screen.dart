import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/notification_helper.dart';

// --- New Section Widgets ---

class _AppearanceSettingsSection extends StatelessWidget {
  const _AppearanceSettingsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingsScreenState._buildSectionHeader(context, 'Tampilan'),
        Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return _SettingsScreenState._buildSettingTile(
              context,
              icon: themeProvider.isDarkMode
                  ? Icons.dark_mode
                  : Icons.light_mode,
              title: 'Tema Gelap',
              subtitle: themeProvider.isDarkMode ? 'Aktif' : 'Nonaktif',
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value
                            ? 'Tema gelap diaktifkan'
                            : 'Tema terang diaktifkan',
                      ),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _NotificationSettingsSection extends StatelessWidget {
  const _NotificationSettingsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingsScreenState._buildSectionHeader(context, 'Notifikasi'),
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return _SettingsScreenState._buildSettingTile(
              context,
              icon: settingsProvider.isDailyReminderEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_off,
              title: 'Pengingat Harian',
                      _SettingsScreenState._buildSectionHeader(context, 'Notifikasi'),
            
                      // Daily reminder toggle
                  ? 'Aktif - 11:00 AM setiap hari'
                  : 'Nonaktif',
              trailing: settingsProvider.isLoading
                  ? const SizedBox(
                      // Updated
                      height: 20.0,
                      width: 20.0,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Switch(
                      value: settingsProvider.isDailyReminderEnabled,
                      onChanged: (value) async {
                        final messenger = ScaffoldMessenger.of(context);
                        await settingsProvider.setDailyReminder(value);

                        if (!context.mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                                      value
                                          ? 'Pengingat harian telah diaktifkan'
                                      // Capture messenger and theme values before awaiting
                                      final messenger = ScaffoldMessenger.of(context);
                                      final primaryColor = Theme.of(context).colorScheme.primary;
                                      final secondaryColor = Theme.of(context).colorScheme.secondary;

                                      await settingsProvider.setDailyReminder(value);

                                      if (!context.mounted) return;
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(value
                                              ? 'Pengingat harian telah diaktifkan'
                                              : 'Pengingat harian telah dinonaktifkan'),
                                          backgroundColor: value ? primaryColor : secondaryColor,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                        return const SizedBox.shrink();
                      }
                    }

            
                      // Test notification action (visible when enabled or in debug)
                      // Test notification tile (shown when reminder enabled or in debug)
                    return _SettingsScreenState._buildSettingTile(
                      context,
                      icon: Icons.notification_important,
                      title: 'Test Notifikasi',
                      subtitle: 'Kirim notifikasi test sekarang',
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        // Ensure NotificationHelper is correctly imported and initialized if needed
                        await NotificationHelper.showInstantTestNotification();
                        if (!context.mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: const Text('Notifikasi test telah dikirim!'),
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    );
                  },
                ),
                          ),
                        );
                      },
                    ),
            );
          },
        ),
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            if (!settingsProvider.isDailyReminderEnabled && !kDebugMode) {
              if (!settingsProvider.isDailyReminderEnabled) {
                return const SizedBox.shrink();
              }
            }

            return _SettingsScreenState._buildSettingTile(
              context,
              icon: Icons.notification_important,
              title: 'Test Notifikasi',
              subtitle: 'Kirim notifikasi test sekarang',
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                // Ensure NotificationHelper is correctly imported and initialized if needed
                await NotificationHelper.showInstantTestNotification();
                if (!context.mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: const Text('Notifikasi test telah dikirim!'),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _AboutSettingsSection extends StatelessWidget {
  final Function(BuildContext) showAboutDialog;
  final Function(BuildContext) showRatingDialog;
  final Function(BuildContext) showHelpDialog;
  final Function(BuildContext) showPrivacyDialog;

  const _AboutSettingsSection({
    required this.showAboutDialog,
    required this.showRatingDialog,
    required this.showHelpDialog,
    required this.showPrivacyDialog,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingsScreenState._buildSectionHeader(context, 'Tentang'),
        _SettingsScreenState._buildSettingTile(
          context,
          icon: Icons.info_outline,
          title: 'Versi Aplikasi',
          subtitle: '1.0.0',
          onTap: () => showAboutDialog(context),
        ),
        _SettingsScreenState._buildSettingTile(
          context,
          icon: Icons.star_outline,
          title: 'Beri Rating',
          subtitle: 'Bantu kami dengan memberikan rating',
          onTap: () => showRatingDialog(context),
        ),
        _SettingsScreenState._buildSettingTile(
          context,
          icon: Icons.help_outline,
          title: 'Bantuan',
          subtitle: 'FAQ dan panduan penggunaan',
          onTap: () => showHelpDialog(context),
        ),
        _SettingsScreenState._buildSettingTile(
          context,
          icon: Icons.privacy_tip_outlined,
          title: 'Kebijakan Privasi',
          subtitle: 'Pelajari bagaimana kami melindungi data Anda',
          onTap: () => showPrivacyDialog(context),
        ),
      ],
    );
  }
}

class _DebugSettingsSection extends StatelessWidget {
  final Function(BuildContext) showResetDialog;

  const _DebugSettingsSection({required this.showResetDialog});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingsScreenState._buildSectionHeader(context, 'Debug'),
        _SettingsScreenState._buildSettingTile(
          context,
          icon: Icons.bug_report_outlined,
          title: 'Reset Pengaturan',
          subtitle: 'Kembalikan ke pengaturan default',
          onTap: () => showResetDialog(context),
        ),
      ],
    );
  }
}

// --- End of New Section Widgets ---

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<SettingsProvider>().loadSettings();
      }
    });
  }

  static Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 20.0,
        ),
      ),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
                style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16.0),
          const _AppearanceSettingsSection(),
          const Divider(height: 32.0),
          const _NotificationSettingsSection(),
          const Divider(height: 32.0),
          _AboutSettingsSection(
            showAboutDialog: _showAboutDialog,
            showRatingDialog: _showRatingDialog,
            showHelpDialog: _showHelpDialog,
            showPrivacyDialog: _showPrivacyDialog,
          ),
          if (kDebugMode) ...[
            const Divider(height: 32.0),
            _DebugSettingsSection(showResetDialog: _showResetDialog),
          ],
          const SizedBox(height: 32.0),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AboutDialog(
          applicationName: 'Restaurant App',
          applicationVersion: '1.0.0',
          applicationIcon: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(
              Icons.restaurant,
              color: Theme.of(context).colorScheme.primary,
              size: 32.0,
            ),
          ),
          children: const [
            Text(
              'Aplikasi untuk menemukan dan menyimpan restoran favorit Anda. \n'
              'Dilengkapi dengan fitur pencarian, detail restoran, review, \n'
              'favorit, dan pengingat harian untuk rekomendasi makan siang.\n\n'
              'Dibuat dengan Flutter dan menggunakan API Dicoding Restaurant.',
            ),
          ],
        );
      },
    );
  }

  void _showRatingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            // Updated: Row was const
              children: [
              Icon(Icons.star, color: Theme.of(context).colorScheme.secondary),
              const SizedBox(width: 8.0),
              const Text('Beri Rating'),
            ],
          ),
          content: const Text(
            'Terima kasih telah menggunakan Restaurant App! \n'
            'Rating Anda sangat berarti untuk pengembangan aplikasi ini.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Nanti Saja'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Fitur rating akan segera tersedia di Play Store!',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Beri Rating'),
            ),
          ],
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Bantuan'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHelpItem(
                  context,
                  '🏠',
                  'Beranda',
                  'Lihat daftar semua restoran yang tersedia',
                ),
                _buildHelpItem(
                  context,
                  '🔍',
                  'Pencarian',
                  'Cari restoran berdasarkan nama atau kata kunci',
                ),
                _buildHelpItem(
                  context,
                  '❤️',
                  'Favorit',
                  'Simpan dan kelola restoran favorit Anda',
                ),
                _buildHelpItem(
                  context,
                  '⚙️',
                  'Pengaturan',
                  'Atur tema, notifikasi, dan preferensi lainnya',
                ),
                _buildHelpItem(
                  context,
                  '🔔',
                  'Pengingat',
                  'Dapatkan notifikasi harian di jam 11:00 AM',
                ),
                _buildHelpItem(
                  context,
                  '⭐',
                  'Review',
                  'Baca dan tulis review untuk restoran',
                ),
                _buildHelpItem(
                  context,
                  '📍',
                  'Detail',
                  'Lihat informasi lengkap, menu, dan lokasi restoran',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Kebijakan Privasi'),
          content: const SingleChildScrollView(
            child: Text(
              'Aplikasi Restaurant App menghormati privasi Anda:\n\n'
              '• Data favorit disimpan secara lokal di perangkat Anda\n'
              '• Pengaturan tema dan notifikasi tersimpan di perangkat\n'
              '• Tidak ada data pribadi yang dikirim ke server\n'
              '• Review yang Anda tulis akan disimpan di server API\n'
              '• Aplikasi memerlukan akses internet untuk mengambil data restoran\n'
              '• Notifikasi hanya digunakan untuk pengingat harian\n\n'
              'Kami berkomitmen untuk melindungi privasi dan keamanan data Anda.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'),
            ),
          ],
        );
      },
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Pengaturan'),
          content: const Text(
            'Apakah Anda yakin ingin mereset semua pengaturan ke default?\n\n'
            'Ini akan:\n'
            '• Mengatur tema ke mode terang\n'
            '• Mematikan pengingat harian\n'
            '• Tidak akan menghapus data favorit',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);

                final messenger = ScaffoldMessenger.of(context);

                final themeProvider = context.read<ThemeProvider>();
                final settingsProvider = context.read<SettingsProvider>();

                await themeProvider.setTheme(ThemeMode.light);
                await settingsProvider.setDailyReminder(false);

                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: const Text('Pengaturan telah direset ke default'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpItem(BuildContext context, String emoji, String title, String description) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20.0)),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4.0),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12.0,
                    height: 1.4,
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
