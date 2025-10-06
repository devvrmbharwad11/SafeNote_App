import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Data/Controllers/NoteController.dart';
import 'NoteViewScreen.dart';
import 'Widget/CustomListTile.dart';

class FolderNotesScreen extends StatelessWidget {
  final String folder;
  const FolderNotesScreen({required this.folder, super.key});

  @override
  Widget build(BuildContext context) {
    final NoteController noteController = Get.find<NoteController>();

    return Scaffold(
      appBar: AppBar(title: Text(folder.tr)),
      body: Obx(() {
        final folderNotes = noteController.notes
            .where((note) => note.folder == folder)
            .toList();
        if (folderNotes.isEmpty) {
          return Center(child: Text('no_notes_in_folder'.tr));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: folderNotes.length,
          itemBuilder: (context, index) {
            final note = folderNotes[index];
            return Card(
              child: CustomListTile(
                title: note.title,
                onTap: () {
                  Get.to(() => NoteViewScreen(note: note));
                },
                onLongPress: () {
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
            );
          },
        );
      }),
    );
  }
}