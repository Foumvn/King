import 'package:flutter/material.dart';
import '../models/media_file_model.dart';
import '../widgets/control_buttons_bar.dart';

class PreviewCard extends StatelessWidget {
  final List<MediaFileModel> mediaFiles;
  final MediaFileModel? currentMedia;
  final int currentIndex;
  final bool isPlaying;
  final Function(MediaFileModel) onMediaTap;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PreviewCard({
    super.key,
    required this.mediaFiles,
    required this.currentMedia,
    required this.currentIndex,
    required this.isPlaying,
    required this.onMediaTap,
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Current Media Preview
        Expanded(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _buildCurrentMedia(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Media Title
        if (currentMedia != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              currentMedia!.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: Center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        const SizedBox(height: 8),
        // Progress indicator for current position
        if (currentMedia != null && currentMedia!.duration != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: LinearProgressIndicator(
              value: _getProgress(),
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        const SizedBox(height: 24),
        // Control Buttons
        ControlButtonsBar(
          isPlaying: isPlaying,
          onPlay: onPlay,
          onPause: onPause,
          onStop: onStop,
          onNext: onNext,
          onPrevious: onPrevious,
        ),
        const SizedBox(height: 16),
        // Media List
        Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: mediaFiles.length,
            itemBuilder: (context, index) {
              final media = mediaFiles[index];
              return GestureDetector(
                onTap: () => onMediaTap(media),
                child: Container(
                  width: 60,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: media == currentMedia
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      width: media == currentMedia ? 2 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: _buildMediaThumbnail(media),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentMedia() {
    if (currentMedia == null) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.tv_off_rounded, color: Colors.white54, size: 64),
              SizedBox(height: 16),
              Text(
                'Aucun média sélectionné',
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Media content
        _buildMediaContent(currentMedia!),
        // Overlay with info
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  currentMedia!.type == MediaType.image
                      ? Icons.image_rounded
                      : Icons.video_library_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${currentIndex + 1}/${mediaFiles.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMediaContent(MediaFileModel media) {
    if (media.thumbnailPath != null) {
      return Image.network(
        media.thumbnailPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.grey[800],
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        (loadingProgress.expectedTotalBytes ?? 1)
                    : null,
                color: Colors.white,
              ),
            ),
          );
        },
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildMediaThumbnail(MediaFileModel media) {
    if (media.thumbnailPath != null) {
      return Image.network(
        media.thumbnailPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue[800]!,
            Colors.purple[800]!,
          ],
        ),
      ),
      child: Icon(
        Icons.tv_rounded,
        color: Colors.white.withOpacity(0.7),
        size: 24,
      ),
    );
  }

  double _getProgress() {
    if (currentMedia == null || currentMedia!.duration == null) return 0.0;

    // This is a mock progress - in a real app you'd track actual playback progress
    return 0.3; // 30% progress for demo
  }
}