import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Constants/Constants.dart';
import '../../Data/Controllers/AuthController.dart';
import '../../Data/Controllers/NoteController.dart';
import '../../Service/LoggerService.dart';
import 'FolderNotesScreen.dart';
import 'NoteDeatilsScreen.dart';
import 'Widget/CustomListTile.dart';
import 'settingscreen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NoteController noteController = Get.find<NoteController>();
    final AuthController authController = Get.find<AuthController>();
    final LoggerService loggerService = Get.find<LoggerService>();

    return GestureDetector(
      onTap: () {
        authController.resetAutoLockTimer();
        loggerService.debug('Home screen tapped, reset auto-lock timer');
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('secure_notes'.tr),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Get.to(() => const SettingsScreen())?.then((_) {
                  authController.resetAutoLockTimer();
                  loggerService.debug(
                    'Returned from settings, reset auto-lock timer',
                  );
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.lock_rounded),
              tooltip: 'lock_app'.tr,
              onPressed: () {
                authController.lock();
                loggerService.debug('App locked from home screen');
              },
            ),
          ],
        ),
        body: Obx(() {
          if (noteController.notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.note_add_rounded,
                    size: 100,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'no_notes'.tr,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              final folderNotes = noteController.notes
                  .where((note) => note.folder == folder)
                  .toList();
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomListTile(
                  title: folder.tr,
                  leading: Icon(folderIcons[folder], color: Colors.deepPurple),
                  onTap: () {
                    Get.to(() => FolderNotesScreen(folder: folder));
                  },
                ),
              );
            },
          );
        }),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            noteController.resetImage();
            Get.to(() => const NoteDetailScreen())?.then((_) {
              authController.resetAutoLockTimer();
              loggerService.debug(
                'Returned from new note screen, reset auto-lock timer',
              );
            });
          },
          tooltip: 'add_note'.tr,
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }
}