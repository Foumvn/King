import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/projection_provider.dart';

class ControlButtonsBar extends StatelessWidget {
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onRandom;

  const ControlButtonsBar({
    super.key,
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.onNext,
    required this.onPrevious,
    required this.onRandom,
  });

  @override
  Widget build(BuildContext context) {
    final projectionProvider = Provider.of<ProjectionProvider>(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: Icons.shuffle_rounded,
            onPressed: onRandom,
            tooltip: 'Diaporama aléatoire',
          ),
          _ControlButton(
            icon: Icons.skip_previous_rounded,
            onPressed: onPrevious,
            tooltip: 'Précédent',
          ),
          if (projectionProvider.isPlaying)
            _ControlButton(
              icon: Icons.pause_rounded,
              onPressed: onPause,
              tooltip: 'Pause',
              isPrimary: true,
            )
          else
            _ControlButton(
              icon: Icons.play_arrow_rounded,
              onPressed: onPlay,
              tooltip: 'Play',
              isPrimary: true,
            ),
          _ControlButton(
            icon: Icons.skip_next_rounded,
            onPressed: onNext,
            tooltip: 'Suivant',
          ),
          _ControlButton(
            icon: Icons.stop_rounded,
            onPressed: onStop,
            tooltip: 'Stop',
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final bool isPrimary;

  const _ControlButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPrimary
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isPrimary
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurfaceVariant,
          size: 24,
        ),
      ),
      tooltip: tooltip,
    );
  }
}