import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/group_provider.dart';
import '../providers/media_provider.dart';
import '../providers/projection_provider.dart';
import '../models/group_model.dart';
import '../models/media_file_model.dart';
import '../widgets/app_header.dart';
import '../widgets/media_grid_item.dart';
import '../widgets/empty_state_widget.dart';
import '../screens/preview_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({
    super.key,
    required this.groupId,
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final mediaProvider = Provider.of<MediaProvider>(context);
    final projectionProvider = Provider.of<ProjectionProvider>(context);

    final group = groupProvider.currentGroup;
    if (group == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Groupe non trouvé'),
        ),
        body: const Center(child: Text('Ce groupe n\'existe pas')),
      );
    }

    final mediaFiles = mediaProvider.getMediaFilesByIds(group.mediaFileIds);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(group.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.preview_rounded),
            onPressed: () {
              if (mediaFiles.isNotEmpty) {
                context.pushNamed('preview');
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_photo_alternate_rounded),
            onPressed: () => _showAddMediaDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          AppHeader(
            title: '${mediaFiles.length} média${mediaFiles.length > 1 ? 's' : ''}',
            showBackButton: true,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: mediaFiles.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.photo_library_rounded,
                    title: 'Aucun média dans ce groupe',
                    message: 'Ajoutez des photos et vidéos pour commencer',
                    actionText: 'Ajouter des médias',
                    onAction: () => _showAddMediaDialog(context),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemCount: mediaFiles.length,
                    itemBuilder: (context, index) {
                      final media = mediaFiles[index];
                      return MediaGridItem(
                        media: media,
                        onTap: () => _showMediaOptions(context, media),
                        onDelete: () => _showDeleteMediaConfirmDialog(context, media),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddMediaDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter des médias'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image_rounded),
              title: const Text('Choisir depuis la galerie'),
              onTap: () {
                // TODO: Implémenter le choix de la galerie
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité en développement')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_present_rounded),
              title: const Text('Parcourir les fichiers'),
              onTap: () {
                // TODO: Implémenter le choix de fichiers
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité en développement')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  void _showMediaOptions(BuildContext context, MediaFileModel media) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(media.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.open_in_new_rounded),
              title: const Text('Afficher'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter l'affichage du média
              },
            ),
            ListTile(
              leading: const Icon(Icons.play_arrow_rounded),
              title: const Text('Projecter sur TV'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter la projection
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded),
              title: const Text('Supprimer'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteMediaConfirmDialog(context, media);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showDeleteMediaConfirmDialog(BuildContext context, MediaFileModel media) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le média'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${media.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implémenter la suppression du média
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Suppression en développement')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}