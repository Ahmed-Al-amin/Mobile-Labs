import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// A reusable animated favorite heart button with pronounced pop animation,
/// playful tilt, and expanding ring burst on toggle.
///
/// Features:
/// - **Elastic Bounce** (`TweenAnimationBuilder`): Scales to 1.55× with `Curves.elasticOut` (350ms)
/// - **Playful Tilt** (`AnimatedRotation`): Tilts ±15° (0.04 turns) during the pop
/// - **Ring Burst** (`TweenAnimationBuilder`): Expanding red ring (16→44, 0.8→0 opacity, 450ms) on favorite
/// - **Crisp Icon Transition** (`AnimatedSwitcher`): Scale + fade between filled/outline (250ms)
class AnimatedFavoriteButton extends StatefulWidget {
  /// Whether the destination is currently favorited.
  final bool isFavorite;

  /// Callback when the favorite state is toggled.
  final VoidCallback onToggle;

  /// The size of the heart icon.
  final double iconSize;

  const AnimatedFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onToggle,
    this.iconSize = 24.0,
  });

  @override
  State<AnimatedFavoriteButton> createState() => _AnimatedFavoriteButtonState();
}

class _AnimatedFavoriteButtonState extends State<AnimatedFavoriteButton>
    with SingleTickerProviderStateMixin {
  // Controllers for the pop animation (scale + rotation)
  double _popProgress = 0.0;
  bool _isPopping = false;

  // Controller for the ring burst animation
  bool _showRing = false;

  void _handleTap() {
    // Don't start a new pop if one is already in progress
    if (_isPopping) return;

    setState(() {
      _isPopping = true;
      _popProgress = 0.0;
    });

    // Call the toggle callback immediately
    widget.onToggle();

    // Trigger the ring burst if we're favoriting (not unfavoriting)
    final willBeFavorite = !widget.isFavorite;
    if (willBeFavorite) {
      _triggerRingBurst();
    }

    // Animate the pop progress: 0.0 → 1.0 → 0.0 over 350ms
    _animatePop();
  }

  void _animatePop() {
    const duration = Duration(milliseconds: 350);

    // Use a Ticker to drive the animation
    late Ticker ticker;

    ticker = Ticker((elapsed) {
      final totalMs = duration.inMilliseconds;
      final elapsedMs = elapsed.inMilliseconds;

      if (elapsedMs >= totalMs) {
        // Animation complete
        if (mounted) {
          setState(() {
            _popProgress = 0.0;
            _isPopping = false;
          });
        }
        ticker.dispose();
        return;
      }

      // Progress from 0.0 to 1.0
      final progress = elapsedMs / totalMs;
      if (mounted) {
        setState(() {
          _popProgress = progress;
        });
      }
    });

    ticker.start();
  }

  void _triggerRingBurst() {
    setState(() {
      _showRing = true;
    });

    const duration = Duration(milliseconds: 450);
    late Ticker ticker;
    ticker = Ticker((elapsed) {
      final totalMs = duration.inMilliseconds;
      final elapsedMs = elapsed.inMilliseconds;

      if (elapsedMs >= totalMs) {
        if (mounted) {
          setState(() {
            _showRing = false;
          });
        }
        ticker.dispose();
        return;
      }
    });

    ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate scale: 1.0 → 1.55 → 1.0 using elasticOut curve
    // We use a custom curve that goes up and down
    double scale = 1.0;
    double rotationTurns = 0.0;

    if (_isPopping) {
      // Use elasticOut for the first half (0.0 to 0.5), then ease back down
      // For a pop that goes up and settles back, we map progress 0-1 to:
      // 0.0 → 1.0 (scale up) → 0.0 (scale down)
      // Using a sinusoidal-like pattern but with elasticOut for the up phase
      if (_popProgress < 0.5) {
        // Up phase: 0.0 to 0.5 maps to 0.0 to 1.0 in elasticOut
        final t = _popProgress * 2.0;
        final curved = Curves.elasticOut.transform(t);
        scale = 1.0 + (0.55 * curved); // 1.0 to 1.55
        rotationTurns = 0.04 * curved; // 0 to 0.04
      } else {
        // Down phase: 0.5 to 1.0 maps to 1.0 to 0.0 with easeOut
        final t = (_popProgress - 0.5) * 2.0;
        final curved = Curves.easeOut.transform(1.0 - t);
        scale = 1.0 + (0.55 * curved); // 1.55 back to 1.0
        rotationTurns = 0.04 * curved; // 0.04 back to 0
      }
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Ring burst animation (behind the heart)
        if (_showRing)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              final size = 16.0 + (44.0 - 16.0) * value; // 16 → 44
              final opacity = 0.8 * (1.0 - value); // 0.8 → 0.0
              return Opacity(
                opacity: opacity,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.red,
                      width: 2.5,
                    ),
                  ),
                ),
              );
            },
          ),

        // Heart icon with pop scale + rotation
        AnimatedRotation(
          turns: rotationTurns,
          duration: const Duration(milliseconds: 50), // Fast response for rotation
          curve: Curves.easeOut,
          child: Transform.scale(
            scale: scale,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInBack,
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: IconButton(
                key: ValueKey(widget.isFavorite ? 'fav_true' : 'fav_false'),
                onPressed: _handleTap,
                icon: Icon(
                  widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: widget.isFavorite ? Colors.red : Colors.grey,
                  size: widget.iconSize,
                ),
                tooltip: widget.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
              ),
            ),
          ),
        ),
      ],
    );
  }
}