import 'package:flutter/material.dart';

import 'app_loading_indicator.dart';

Future<void> showZoomablePhotoViewer(
  BuildContext context, {
  required List<String> photoUrls,
  int initialIndex = 0,
}) {
  if (photoUrls.isEmpty) return Future.value();
  final safeInitialIndex = initialIndex.clamp(0, photoUrls.length - 1);
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ZoomablePhotoViewer(
        photoUrls: photoUrls,
        initialIndex: safeInitialIndex,
      ),
    ),
  );
}

class ZoomablePhotoViewer extends StatefulWidget {
  const ZoomablePhotoViewer({
    super.key,
    required this.photoUrls,
    this.initialIndex = 0,
  });

  final List<String> photoUrls;
  final int initialIndex;

  @override
  State<ZoomablePhotoViewer> createState() => _ZoomablePhotoViewerState();
}

class _ZoomablePhotoViewerState extends State<ZoomablePhotoViewer> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late int _currentIndex = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: widget.photoUrls.length > 1
            ? Text('${_currentIndex + 1} / ${widget.photoUrls.length}')
            : null,
      ),
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.photoUrls.length,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          itemBuilder: (context, index) => _ZoomableNetworkPhoto(
            key: ValueKey(widget.photoUrls[index]),
            photoUrl: widget.photoUrls[index],
          ),
        ),
      ),
    );
  }
}

class _ZoomableNetworkPhoto extends StatefulWidget {
  const _ZoomableNetworkPhoto({super.key, required this.photoUrl});

  final String photoUrl;

  @override
  State<_ZoomableNetworkPhoto> createState() => _ZoomableNetworkPhotoState();
}

class _ZoomableNetworkPhotoState extends State<_ZoomableNetworkPhoto> {
  final _transformationController = TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
      return;
    }

    const scale = 2.5;
    final position = _doubleTapDetails?.localPosition ?? Offset.zero;
    _transformationController.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(
        -position.dx * (scale - 1),
        -position.dy * (scale - 1),
        0,
      );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 1,
        maxScale: 5,
        child: Center(
          child: Image.network(
            widget.photoUrl,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : const AppLoadingIndicator(),
            errorBuilder: (_, _, _) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white70,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}
