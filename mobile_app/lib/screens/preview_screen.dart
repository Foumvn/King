import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/group_provider.dart';
import '../providers/media_provider.dart';
import '../providers/projection_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/preview_card.dart';
import '../widgets/control_buttons_bar.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final projectionProvider = Provider.of<ProjectionProvider>(context);
    final groupProvider = Provider.of<GroupProvider>(context);
    final mediaProvider = Provider.of<MediaProvider>(context);

    final currentGroup = groupProvider.currentGroup;
    final groupName = currentGroup?.name;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Preview TV',
              showBackButton: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    PreviewCard(
                      currentMedia: projectionProvider.currentMedia,
                      groupName: groupName,
                      isConnected: projectionProvider.isConnected,
                    ),
                    const SizedBox(height: 24),
                    if (projectionProvider.currentMedia != null) ...[
                      _buildMediaInfo(projectionProvider.currentMedia!),
                      const SizedBox(height: 24),
                    ],
                    ControlButtonsBar(
                      onPlay: () {
                        projectionProvider.play();
                        // TODO: Envoyer commande play via WebSocket
                      },
                      onPause: () {
                        projectionProvider.pause();
                        // TODO: Envoyer commande pause via WebSocket
                      },
                      onStop: () {
                        projectionProvider.stop();
                        // TODO: Envoyer commande stop via WebSocket
                      },
                      onNext: () {
                        if (currentGroup != null) {
                          final mediaFiles = mediaProvider
                              .getMediaFilesByIds(currentGroup.mediaFileIds);
                          projectionProvider.nextMedia(mediaFiles);
                          // TODO: Envoyer commande next via WebSocket
                        }
                      },
                      onPrevious: () {
                        if (currentGroup != null) {
                          final mediaFiles = mediaProvider
                              .getMediaFilesByIds(currentGroup.mediaFileIds);
                          projectionProvider.previousMedia(mediaFiles);
                          // TODO: Envoyer commande previous via WebSocket
                        }
                      },
                      onRandom: () {
                        projectionProvider.play();
                        // TODO: Démarrer diaporama aléatoire via WebSocket
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaInfo(MediaFileModel media) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informations du média',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  media.type == MediaType.image
                      ? Icons.image_rounded
                      : Icons.videocam_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  media.type == MediaType.image ? 'Image' : 'Vidéo',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Nom: ${media.name}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (media.duration != null) ...[
              const SizedBox(height: 8),
              Text(
                'Durée: ${_formatDuration(media.duration!)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Ajouté: ${_formatDate(media.addedAt)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    return '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}