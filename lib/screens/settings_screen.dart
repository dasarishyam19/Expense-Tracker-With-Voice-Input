import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/settings_service.dart';
import '../services/backup_service.dart';
import '../services/security_service.dart';
import '../services/expense_service.dart';
import '../services/category_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final settings = Provider.of<SettingsService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Appearance'),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('App Theme'),
            subtitle: Text(settings.themeMode.name.toUpperCase()),
            trailing: DropdownButton<ThemeMode>(
              value: settings.themeMode,
              onChanged: (ThemeMode? newMode) {
                if (newMode != null) settings.setThemeMode(newMode);
              },
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text('System'),
                ),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),

          _buildSectionHeader('Security'),
          FutureBuilder<bool>(
            future: SecurityService.canCheckBiometrics(),
            builder: (context, snapshot) {
              final canCheck = snapshot.data ?? false;
              return ListTile(
                leading: const Icon(Icons.fingerprint),
                title: const Text('Biometric Lock'),
                subtitle: Text(
                  canCheck
                      ? 'Secure your data with Fingerprint/Face'
                      : 'Biometrics not available',
                ),
                trailing: Switch(
                  value: settings.biometricEnabled,
                  onChanged: canCheck
                      ? (val) => settings.setBiometricEnabled(val)
                      : null,
                ),
              );
            },
          ),

          _buildSectionHeader('Data Management'),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Backup Local Data'),
            subtitle: const Text('Export your data to a CSV file'),
            onTap: () async {
              final path = await BackupService.exportData();
              if (path != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Backup exported & shared successfully!'),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.restore_outlined),
            title: const Text('Restore Data'),
            subtitle: const Text('Warning: This will overwrite current data'),
            onTap: () => _confirmRestore(context),
          ),

          _buildSectionHeader('About'),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: 'Expense Tracker',
            applicationVersion: '1.1.0',
            applicationLegalese: '© 2026 local-only & private',
            child: Text('India\'s smartest local-first expense tracker.'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  void _confirmRestore(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Backup?'),
        content: const Text(
          'This will DELETE all your current expenses and replace them with the backup data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              bool success = await BackupService.importData();
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Restored successfully! Restarting app...'),
                  ),
                );
                // In a real app, you might want to force a reload or restart
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text(
              'RESTORE NOW',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
