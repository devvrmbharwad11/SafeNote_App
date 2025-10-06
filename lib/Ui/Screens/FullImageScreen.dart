import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Service/LoggerService.dart';
class FullImageScreen extends StatelessWidget {
  final String imagePath;
  const FullImageScreen({required this.imagePath, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Full Image')),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          scaleEnabled: true,
          minScale: 1.0,
          maxScale: 5.0,
          child: Image.file(
            File(imagePath),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              Get.find<LoggerService>().error(
                'Failed to load full image: $imagePath',
                error: error,
              );
              return const Icon(Icons.broken_image, size: 200);
            },
          ),
        ),
      ),
    );
  }
}