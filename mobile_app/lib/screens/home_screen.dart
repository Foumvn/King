import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/group_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/group_card.dart';
import '../widgets/empty_state_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _showCreateGroupDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau groupe'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nom du groupe',
            hintText: 'Entrez le nom du groupe...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context.read<GroupProvider>().addGroup(controller.text.trim());
                Navigator.of(context).pop();
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _showEditGroupDialog(GroupModel group) {
    final TextEditingController controller = TextEditingController(text: group.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renommer le groupe'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nouveau nom',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context.read<GroupProvider>().updateGroup(group.id, controller.text.trim());
                Navigator.of(context).pop();
              }
            },
            child: const Text('Renommer'),
          ),
        ],
      ),
    );
  }

  void _showDeleteGroupDialog(GroupModel group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le groupe'),
        content: Text('Êtes-vous sûr de vouloir supprimer le groupe "${group.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              context.read<GroupProvider>().deleteGroup(group.id);
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              title: 'TV Controller',
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_rounded),
                  onPressed: () => context.push('/settings'),
                  tooltip: 'Paramètres',
                ),
              ],
            ),
          ),
          if (_currentIndex == 0) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    FilledButton(
                      onPressed: _showCreateGroupDialog,
                      child: const Row(
                        children: [
                          Icon(Icons.add_rounded),
                          SizedBox(width: 8),
                          Text('Nouveau groupe'),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => context.push('/preview'),
                      icon: const Icon(Icons.tv_rounded),
                      tooltip: 'Preview TV',
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: groupProvider.groups.isEmpty
                  ? SliverToBoxAdapter(
                      child: EmptyStateWidget(
                        title: 'Aucun groupe',
                        description: 'Commencez par créer votre premier groupe pour organiser vos médias',
                        buttonText: 'Créer un groupe',
                        onButtonPressed: _showCreateGroupDialog,
                        icon: Icons.folder_rounded,
                      ),
                    )
                  : SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.2,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final group = groupProvider.groups[index];
                          return GroupCard(
                            group: group,
                            onTap: () => context.push('/group/${group.id}'),
                            onEdit: () => _showEditGroupDialog(group),
                            onDelete: () => _showDeleteGroupDialog(group),
                          );
                        },
                        childCount: groupProvider.groups.length,
                      ),
                    ),
            ),
          ],
          if (_currentIndex == 1) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Tous les fichiers',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            // TODO: Implémenter la grille de tous les fichiers
          ],
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.folder_rounded),
            label: 'Groupes',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_rounded),
            label: 'Tous les fichiers',
          ),
        ],
      ),
    );
  }
}