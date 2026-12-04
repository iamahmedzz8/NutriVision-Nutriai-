import 'package:material_ui/material_ui.dart';

/// A short entrance for sections that become visible when a screen opens.
class NutriReveal extends StatefulWidget {
  final Widget child;
  final bool play;
  final double start;

  const NutriReveal({
    super.key,
    required this.child,
    this.play = true,
    this.start = 0,
  }) : assert(start >= 0 && start < 1);

  @override
  State<NutriReveal> createState() => _NutriRevealState();
}

class _NutriRevealState extends State<NutriReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant NutriReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play != oldWidget.play) {
      _syncAnimation(restart: widget.play);
    }
  }

  void _syncAnimation({bool restart = false}) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _controller.value = widget.play ? 1 : 0;
    } else if (!widget.play) {
      _controller.value = 0;
    } else if (restart) {
      _controller.forward(from: 0);
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = Curves.easeOutCubic.transform(
          ((_controller.value - widget.start) / (1 - widget.start)).clamp(
            0.0,
            1.0,
          ),
        );
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - progress)),
            child: child,
          ),
        );
      },
    );
  }
}
