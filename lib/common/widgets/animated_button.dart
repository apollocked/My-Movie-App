import 'package:flutter/material.dart';

class AnimatedButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  // null = theme: ink fill (primary) with onPrimary text.
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double? width;
  final double height;
  final double borderRadius;
  final IconData? icon;
  final bool isLoading;

  const AnimatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.width,
    this.height = 52,
    this.borderRadius = 14,
    this.icon,
    this.isLoading = false,
  });

  const AnimatedButton.text({
    super.key,
    required this.text,
    required this.onPressed,
    this.foregroundColor,
    this.width,
    this.height = 44,
    this.borderRadius = 14,
    this.icon,
    this.isLoading = false,
  }) : backgroundColor = Colors.transparent,
       borderColor = null;

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _animation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasBorder = widget.borderColor != null;
    final scheme = Theme.of(context).colorScheme;
    final bg = widget.backgroundColor ?? scheme.primary;
    final isFilled = !hasBorder && bg.a > 0;
    final fg = widget.foregroundColor ??
        (isFilled ? scheme.onPrimary : scheme.onSurface);

    final button = SizedBox(
      width: widget.width,
      height: widget.height,
      child: Material(
        color: hasBorder ? Colors.transparent : bg,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          onTap: widget.isLoading ? null : widget.onPressed,
          child: Container(
            decoration: hasBorder
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: widget.borderColor!,
                      width: 1.5,
                    ),
                  )
                : null,
            alignment: Alignment.center,
            child: widget.isLoading
                ? SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          fg),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: fg, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    final enabled = widget.onPressed != null && !widget.isLoading;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.isLoading ? widget.text : null,
      child: Listener(
      onPointerDown: (_) {
        if (enabled) _controller.forward();
      },
      onPointerUp: (_) => _controller.reverse(),
      onPointerCancel: (_) => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, child) => Transform.scale(
          scale: _animation.value,
          child: child,
        ),
        child: button,
      ),
      ),
    );
  }
}
