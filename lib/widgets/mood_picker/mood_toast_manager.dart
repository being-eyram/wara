import 'package:flutter/material.dart';

class MoodToastManager {
  static OverlayEntry? _currentToast;

  static void show(BuildContext context, String message, RenderBox targetBox) {
    // Remove any existing toast
    _currentToast?.remove();

    final overlay = Overlay.of(context);

    final targetOffset = targetBox.localToGlobal(Offset.zero);
    final targetSize = targetBox.size;

    final entry = OverlayEntry(
      builder: (context) => Positioned(
        left: targetOffset.dx,
        top: targetOffset.dy + targetSize.height + 20, // 👈 20px below
        child: _ToastWidget(message: message),
      ),
    );

    _currentToast = entry;
    overlay.insert(entry);

    // Auto remove after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
      if (_currentToast == entry) _currentToast = null;
    });
  }
}

class _ToastWidget extends StatefulWidget {
  const _ToastWidget({required this.message});
  final String message;

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 250))
      ..forward();
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.message,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
