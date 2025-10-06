import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Data/Controllers/AuthController.dart';
import '../../Data/Controllers/NoteController.dart';
import '../../Data/Model/NoteModel.dart';
import '../../Service/LoggerService.dart';
import 'FullImageScreen.dart';
import 'NoteDeatilsScreen.dart';

class NoteViewScreen extends StatelessWidget {
  final Note note;
  const NoteViewScreen({required this.note, super.key});

  @override
  Widget build(BuildContext context) {
    final NoteController noteController = Get.find<NoteController>();
    final AuthController authController = Get.find<AuthController>();
    final LoggerService loggerService = Get.find<LoggerService>();
    final decryptedContent = authController.isAuthenticated.value
        ? noteController.cipherService.decryptText(
      note.encryptedContent,
      authController.getMasterPin() ?? '',
    )
        : 'locked'.tr;
    final isPasswordNote = note.folder == 'password';
    final obscureText = true.obs;

    return Scaffold(
      appBar: AppBar(
        title: Text(note.title),

        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'edit_note'.tr,
            onPressed: () {
              noteController.imagePath.value = note.imagePath;
              noteController.selectedFolder.value = note.folder;
              Get.to(() => NoteDetailScreen(note: note));
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'delete_note'.tr,
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: Text('delete_note'.tr),
                  content: Text('delete_confirm'.tr),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('cancel'.tr),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        noteController.deleteNote(note.id);
                        Get.back();
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: Text('delete'.tr),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'folder'.tr + ': ${note.folder.tr}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              // Wrap only the reactive content in Obx
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: isPasswordNote
                        ? Obx(() => Text(
                      obscureText.value
                          ? '•' * decryptedContent.length
                          : decryptedContent,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ))
                        : Text(
                      decryptedContent,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  if (isPasswordNote)
                    Obx(() => IconButton(
                      icon: Icon(
                        obscureText.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        obscureText.toggle();
                        loggerService.debug(
                          'Toggled password visibility for note: ${note.title}',
                        );
                      },
                    )),
                ],
              ),
              const SizedBox(height: 16),
              if (note.imagePath != null &&
                  File(note.imagePath!).existsSync()) ...[
                GestureDetector(
                  onTap: () {
                    Get.to(() => FullImageScreen(imagePath: note.imagePath!));
                    loggerService.debug(
                      'Opened full image view for: ${note.imagePath}',
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(note.imagePath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 200,
                      errorBuilder: (context, error, stackTrace) {
                        loggerService.error(
                          'Failed to load image: ${note.imagePath}',
                          error: error,
                        );
                        return const Icon(Icons.broken_image, size: 200);
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}