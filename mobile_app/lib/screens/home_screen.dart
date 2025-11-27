import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/group_provider.dart';
import '../providers/media_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/group_card.dart';
import '../widgets/empty_state_widget.dart';
import '../screens/group_detail_screen.dart';
import '../screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _groupNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final mediaProvider = Provider.of<MediaProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'TV Controller',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          const AppHeader(
            title: 'Mes Groupes',
            showBackButton: false,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: groupProvider.groups.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.folder_rounded,
                    title: 'Aucun groupe créé',
                    message: 'Créez votre premier groupe pour commencer',
                    actionText: 'Créer un groupe',
                    onAction: () => _showCreateGroupDialog(context),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: groupProvider.groups.length,
                    itemBuilder: (context, index) {
                      final group = groupProvider.groups[index];
                      return GroupCard(
                        group: group,
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/group/${group.id}',
                        ),
                        onDelete: () => _showDeleteConfirmDialog(context, group),
                        onEdit: () => _showEditGroupDialog(context, group),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroupDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau Groupe'),
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer un nouveau groupe'),
        content: TextField(
          controller: _groupNameController,
          decoration: const InputDecoration(
            hintText: 'Nom du groupe',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          onSubmitted: (_) => _createGroup(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => _createGroup(context),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _createGroup(BuildContext context) {
    if (_groupNameController.text.trim().isNotEmpty) {
      Provider.of<GroupProvider>(context, listen: false)
          .addGroup(_groupNameController.text.trim());
      _groupNameController.clear();
      Navigator.pop(context);
    }
  }

  void _showEditGroupDialog(BuildContext context, dynamic group) {
    final TextEditingController editController = TextEditingController(text: group.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renommer le groupe'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(
            hintText: 'Nouveau nom',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          onSubmitted: (_) => _updateGroup(context, group.id, editController.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => _updateGroup(context, group.id, editController.text),
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );
  }

  void _updateGroup(BuildContext context, String groupId, String newName) {
    if (newName.trim().isNotEmpty) {
      Provider.of<GroupProvider>(context, listen: false)
          .updateGroup(groupId, newName.trim());
      Navigator.pop(context);
    }
  }

  void _showDeleteConfirmDialog(BuildContext context, dynamic group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le groupe'),
        content: Text('Êtes-vous sûr de vouloir supprimer le groupe "${group.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<GroupProvider>(context, listen: false)
                  .deleteGroup(group.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }
}