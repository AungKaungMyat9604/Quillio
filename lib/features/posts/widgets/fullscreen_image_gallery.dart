import 'dart:io';

import 'package:flutter/material.dart';

/// Swipe between images; pinch to zoom.
class FullscreenImageGalleryPage extends StatefulWidget {
  const FullscreenImageGalleryPage({
    super.key,
    required this.imagePaths,
    this.initialIndex = 0,
  });

  final List<String> imagePaths;
  final int initialIndex;

  @override
  State<FullscreenImageGalleryPage> createState() =>
      _FullscreenImageGalleryPageState();
}

class _FullscreenImageGalleryPageState extends State<FullscreenImageGalleryPage> {
  late final PageController _pageController;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.imagePaths.length - 1);
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paths = widget.imagePaths;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: paths.length > 1
            ? Text('${_index + 1} / ${paths.length}')
            : const Text('Image'),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _index = i),
        itemCount: paths.length,
        itemBuilder: (context, i) {
          return Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              child: Image.file(
                File(paths[i]),
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Icon(
                  Icons.broken_image,
                  color: Colors.white54,
                  size: 64,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
