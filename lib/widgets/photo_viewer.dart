import 'package:flutter/material.dart';

import '../theme.dart';

/// Full-screen photo viewer like Divar ads: swipe between photos,
/// pinch to zoom, double-tap to zoom in/out, close with the × button
/// (top-right, RTL rule) or the phone back button.
Future<void> showPhotoViewer(
  BuildContext context, {
  required List<String> images,
  int initialIndex = 0,
  IconData fallbackIcon = Icons.image_outlined,
}) {
  if (images.isEmpty) return Future<void>.value();
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _PhotoViewerPage(
        images: images,
        initialIndex: initialIndex.clamp(0, images.length - 1),
        fallbackIcon: fallbackIcon,
      ),
    ),
  );
}

class _PhotoViewerPage extends StatefulWidget {
  const _PhotoViewerPage({
    required this.images,
    required this.initialIndex,
    required this.fallbackIcon,
  });

  final List<String> images;
  final int initialIndex;
  final IconData fallbackIcon;

  @override
  State<_PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<_PhotoViewerPage> {
  late final PageController _pageController =
      PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;
  bool _zoomed = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _fa(int value) {
    const digits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    return value.toString().split('').map((c) {
      final d = int.tryParse(c);
      return d == null ? c : digits[d];
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              key: const ValueKey<String>('photo-viewer-pages'),
              controller: _pageController,
              physics: _zoomed
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) => _ZoomablePhoto(
                imagePath: widget.images[index],
                fallbackIcon: widget.fallbackIcon,
                onZoomChanged: (zoomed) {
                  if (index == _page && zoomed != _zoomed) {
                    setState(() => _zoomed = zoomed);
                  }
                },
              ),
            ),
            SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Semantics(
                      button: true,
                      label: 'بستن',
                      child: Material(
                        color: Colors.white.withAlpha(230),
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const ValueKey<String>('photo-viewer-close'),
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).pop(),
                          child: const SizedBox.square(
                            dimension: 44,
                            child: Icon(
                              Icons.close_rounded,
                              color: Ui.ink,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.images.length > 1)
                    Positioned(
                      top: 20,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(140),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_fa(_page + 1)} از ${_fa(widget.images.length)}',
                            style: Ui.label.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  if (widget.images.length > 1)
                    Positioned(
                      bottom: 22,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:
                            List.generate(widget.images.length, (index) {
                          final active = index == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? Ui.primary
                                  : Colors.white.withAlpha(170),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({
    required this.imagePath,
    required this.fallbackIcon,
    required this.onZoomChanged,
  });

  final String imagePath;
  final IconData fallbackIcon;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final TransformationController _controller = TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_reportZoom);
  }

  @override
  void dispose() {
    _controller.removeListener(_reportZoom);
    _controller.dispose();
    super.dispose();
  }

  void _reportZoom() {
    widget.onZoomChanged(_controller.value.getMaxScaleOnAxis() > 1.05);
  }

  void _handleDoubleTap() {
    if (_controller.value.getMaxScaleOnAxis() > 1.05) {
      _controller.value = Matrix4.identity();
      return;
    }
    final position = _doubleTapDetails?.localPosition ?? Offset.zero;
    const scale = 2.5;
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        -position.dx * (scale - 1),
        -position.dy * (scale - 1),
        0,
        1,
      )
      ..scaleByDouble(scale, scale, scale, 1);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 1,
        maxScale: 4,
        child: Center(
          child: Image.asset(
            widget.imagePath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) => Icon(
              widget.fallbackIcon,
              color: Ui.rose,
              size: 80,
            ),
          ),
        ),
      ),
    );
  }
}
