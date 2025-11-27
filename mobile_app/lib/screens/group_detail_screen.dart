import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/group_model.dart';
import '../providers/group_provider.dart';
import '../providers/media_provider.dart';
import '../providers/projection_provider.dart';
import '../services/websocket_service.dart';
import '../widgets/app_header.dart';
import '../widgets/media_grid_item.dart';
import '../widgets/control_buttons_bar.dart';
import '../widgets/empty_state_widget.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late WebSocketService _webSocketService;
  final Set<String> _selectedMedia = {};

  @override
  void initState() {
    super.initState();
    _webSocketService = WebSocketService('ws://localhost:8080');
    _connectToWebSocket();
  }

  void _connectToWebSocket() async {
    final connected = await _webSocketService.connect();
    if (connected) {
      context.read<ProjectionProvider>().setConnected(true);
    }
  }

  void _sendToTV(String mediaId) {
    final mediaProvider = context.read<MediaProvider>();
    final media = mediaProvider.getMediaById(mediaId);
    if (media != null) {
      _webSocketService.sendImageToTV(media.path, widget.groupId);
      context.read<ProjectionProvider>().setCurrentMedia(media, widget.groupId);
    }
  }

  void _startSlideshow() {
    _webSocketService.startSlideshow(widget.groupId);
    context.read<ProjectionProvider>().play();
  }

  void _showAddMediaDialog() {
    // TODO: Implémenter la sélection de fichiers
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter des médias'),
        content: const Text('Fonctionnalité à implémenter : sélection depuis la galerie'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final mediaProvider = Provider.of<MediaProvider>(context);
    final projectionProvider = Provider.of<ProjectionProvider>(context);

    final group = groupProvider.currentGroup ??
        groupProvider.groups.firstWhere((g) => g.id == widget.groupId);
    final mediaFiles = mediaProvider.getMediaFilesByIds(group.mediaFileIds);

    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            title: group.name,
            showBackButton: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.tv_rounded),
                onPressed: () => context.push('/preview'),
                tooltip: 'Preview TV',
              ),
              IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: _showAddMediaDialog,
                tooltip: 'Ajouter des médias',
              ),
            ],
          ),
          Expanded(
            child: mediaFiles.isEmpty
                ? EmptyStateWidget(
                    title: 'Aucun média',
                    description: 'Ajoutez des images ou vidéos à ce groupe pour commencer la projection',
                    buttonText: 'Ajouter des médias',
                    onButtonPressed: _showAddMediaDialog,
                    icon: Icons.photo_library_rounded,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: mediaFiles.length,
                    itemBuilder: (context, index) {
                      final media = mediaFiles[index];
                      return MediaGridItem(
                        media: media,
                        isSelected: _selectedMedia.contains(media.id),
                        onTap: () => _sendToTV(media.id),
                        onLongPress: () {
                          setState(() {
                            if (_selectedMedia.contains(media.id)) {
                              _selectedMedia.remove(media.id);
                            } else {
                              _selectedMedia.add(media.id);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ControlButtonsBar(
              onPlay: _startSlideshow,
              onPause: () {
                _webSocketService.controlPlayback('pause');
                projectionProvider.pause();
              },
              onStop: () {
                _webSocketService.controlPlayback('stop');
                projectionProvider.stop();
              },
              onNext: () {
                _webSocketService.controlPlayback('next');
                projectionProvider.nextMedia(mediaFiles);
              },
              onPrevious: () {
                _webSocketService.controlPlayback('previous');
                projectionProvider.previousMedia(mediaFiles);
              },
              onRandom: _startSlideshow,
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedMedia.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                for (final mediaId in _selectedMedia) {
                  _sendToTV(mediaId);
                }
                setState(() {
                  _selectedMedia.clear();
                });
              },
              icon: const Icon(Icons.send_rounded),
              label: Text('Envoyer (${_selectedMedia.length})'),
            )
          : null,
    );
  }

  @override
  void dispose() {
    _webSocketService.disconnect();
    super.dispose();
  }
}