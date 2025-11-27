import 'package:flutter/material.dart';
import '../widgets/app_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _serverUrlController = TextEditingController(
    text: 'ws://localhost:8080',
  );
  final TextEditingController _slideshowIntervalController = TextEditingController(
    text: '5',
  );

  bool _darkMode = true;
  int _gridSize = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Paramètres',
              showBackButton: true,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSectionHeader('Connexion'),
                  _buildTextField(
                    controller: _serverUrlController,
                    label: 'URL du serveur WebSocket',
                    icon: Icons.link_rounded,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Apparence'),
                  _buildSwitchSetting(
                    title: 'Mode sombre',
                    value: _darkMode,
                    onChanged: (value) => setState(() => _darkMode = value),
                    icon: Icons.dark_mode_rounded,
                  ),
                  _buildListTileSetting(
                    title: 'Taille de la grille',
                    subtitle: '$_gridSize colonnes',
                    icon: Icons.grid_view_rounded,
                    onTap: _showGridSizeDialog,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Diaporama'),
                  _buildTextField(
                    controller: _slideshowIntervalController,
                    label: 'Intervalle (secondes)',
                    icon: Icons.timer_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('À propos'),
                  _buildAboutCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildSwitchSetting({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildListTileSetting({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }

  void _showGridSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Taille de la grille'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [2, 3, 4]
              .map(
                (size) => RadioListTile<int>(
                  title: Text('$size colonnes'),
                  value: size,
                  groupValue: _gridSize,
                  onChanged: (value) {
                    setState(() {
                      _gridSize = value!;
                    });
                    Navigator.of(context).pop();
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TV Controller',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Version 1.0.0',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Application de contrôle TV moderne',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    _slideshowIntervalController.dispose();
    super.dispose();
  }
}