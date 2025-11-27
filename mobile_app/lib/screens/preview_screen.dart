import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/group_provider.dart';
import '../providers/media_provider.dart';
import '../providers/projection_provider.dart';
import '../models/media_file_model.dart';
import '../widgets/app_header.dart';
import '../widgets/preview_card.dart';
import '../widgets/control_buttons_bar.dart';
import '../widgets/empty_state_widget.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final mediaProvider = Provider.of<MediaProvider>(context);
    final projectionProvider = Provider.of<ProjectionProvider>(context);

    final currentGroup = groupProvider.currentGroup;
    if (currentGroup == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Aucun groupe sélectionné'),
        ),
        body: const Center(child: Text('Veuillez sélectionner un groupe d\'abord')),
      );
    }

    final mediaFiles = mediaProvider.getMediaFilesByIds(currentGroup.mediaFileIds);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Preview'),
        actions: [
          IconButton(
            icon: Icon(
              projectionProvider.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: Colors.white,
            ),
            onPressed: () {
              if (projectionProvider.isPlaying) {
                projectionProvider.pause();
              } else {
                projectionProvider.play();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          AppHeader(
            title: currentGroup.name,
            showBackButton: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.tv_rounded, color: Colors.white),
                onPressed: () {
                  // TODO: Implémenter la connexion TV
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: mediaFiles.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.preview_rounded,
                    title: 'Aucun média à prévisualiser',
                    message: 'Ajoutez des médias au groupe pour les prévisualiser',
                    actionText: 'Ajouter des médias',
                    onAction: () => Navigator.pop(context),
                  )
                : PreviewCard(
                    mediaFiles: mediaFiles,
                    currentMedia: projectionProvider.currentMedia,
                    currentIndex: projectionProvider.currentIndex,
                    isPlaying: projectionProvider.isPlaying,
                    onMediaTap: (media) => projectionProvider.setCurrentMedia(media, currentGroup.id),
                    onPlay: () => projectionProvider.play(),
                    onPause: () => projectionProvider.pause(),
                    onStop: () => projectionProvider.stop(),
                    onNext: () => projectionProvider.nextMedia(mediaFiles),
                    onPrevious: () => projectionProvider.previousMedia(mediaFiles),
                  ),
          ),
        ],
      ),
    );
  }
}