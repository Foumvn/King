import 'package:flutter/material.dart';
import '../providers/websocket_service.dart';
import '../widgets/app_header.dart';
import '../widgets/empty_state_widget.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _serverUrlController = TextEditingController();
  bool _isConnected = false;
  WebSocketService? _websocketService;

  @override
  void initState() {
    super.initState();
    _serverUrlController.text = 'ws://localhost:8080';
  }

  @override
  void dispose() {
    _websocketService?.disconnect();
    _serverUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Paramètres'),
      ),
      body: Column(
        children: [
          const AppHeader(
            title: 'Configuration Serveur',
            showBackButton: false,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _serverUrlController,
                  decoration: const InputDecoration(
                    labelText: 'URL du serveur WebSocket',
                    border: OutlineInputBorder(),
                    hintText: 'ws://localhost:8080',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isConnected ? _disconnect : _connect,
                        child: Text(_isConnected ? 'Se déconnecter' : 'Se connecter'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const AppHeader(
            title: 'À propos',
            showBackButton: false,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_rounded),
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0'),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon.code_rounded,
                    title: const Text('Développé par'),
                    subtitle: const Text('TV Controller Team'),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.privacy_tip_rounded),
                    title: const Text('Politique de confidentialité'),
                    onTap: () {
                      // TODO: Ajouter politique de confidentialité
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _connect() async {
    if (_serverUrlController.text.trim().isNotEmpty) {
      setState(() {
        _websocketService = WebSocketService(_serverUrlController.text.trim());
        _isConnected = false;
      });

      final connected = await _websocketService!.connect();
      if (mounted) {
        setState(() {
          _isConnected = connected;
        });

        if (connected) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Connecté au serveur !')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Échec de la connexion au serveur')),
          );
        }
      }
    }
  }

  void _disconnect() {
    _websocketService?.disconnect();
    setState(() {
      _isConnected = false;
      _websocketService = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Déconnecté du serveur')),
      );
    }
  }
}