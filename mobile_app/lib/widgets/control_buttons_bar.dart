import 'package:flutter/material.dart';

class ControlButtonsBar extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const ControlButtonsBar({
    super.key,
    required this.isPlaying,
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Previous Button
          _buildIconButton(
            context,
            icon: Icons.skip_previous_rounded,
            onPressed: onPrevious,
            size: 48,
          ),
          const SizedBox(width: 16),

          // Play/Pause Button
          _buildIconButton(
            context,
            icon: isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
            onPressed: isPlaying ? onPause : onPlay,
            size: 64,
            color: Colors.white,
          ),
          const SizedBox(width: 16),

          // Next Button
          _buildIconButton(
            context,
            icon: Icons.skip_next_rounded,
            onPressed: onNext,
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onPressed,
    required double size,
    Color? color,
  }) {
    return IconButton(
      icon: Icon(
        icon,
        size: size,
        color: color ?? Colors.white.withOpacity(0.8),
      ),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.2),
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
        minimumSize: Size(size, size),
      ),
    );
  }
}