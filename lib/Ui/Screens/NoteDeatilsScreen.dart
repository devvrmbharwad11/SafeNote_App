import 'dart:io';
import 'package:easysafe/Data/Controllers/AuthController.dart';
import 'package:easysafe/Data/Controllers/NoteController.dart';
import 'package:easysafe/Data/Model/NoteModel.dart';
import 'package:easysafe/Service/LoggerService.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../Constants/Constants.dart';
import 'FullImageScreen.dart';
import 'Widget/CustomButton.dart';
import 'Widget/CustomTextField.dart';

class NoteDetailScreen extends StatelessWidget {
  final Note? note;
  const NoteDetailScreen({this.note, super.key});

  @override
  Widget build(BuildContext context) {
    final NoteController noteController = Get.find<NoteController>();
    final AuthController authController = Get.find<AuthController>();
    final LoggerService loggerService = Get.find<LoggerService>();
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    if (note != null) {
      titleController.text = note!.title;
      contentController.text = authController.isAuthenticated.value
          ? noteController.cipherService.decryptText(
              note!.encryptedContent,
              authController.getMasterPin() ?? '',
            )
          : 'locked'.tr;
      noteController.imagePath.value = note!.imagePath;
      noteController.selectedFolder.value = note!.folder;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(note == null ? 'new_note'.tr : 'edit_note'.tr),
        leading: IconButton(onPressed: (){
          noteController.resetImage();
          Get.back();
        }, icon: Icon(Icons.arrow_back)),
        actions: [
          if (note != null)
            IconButton(
              icon: const Icon(Icons.delete_rounded),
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
                          noteController.deleteNote(note!.id);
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
          IconButton(
            icon: const Icon(Icons.save_rounded),
            tooltip: 'save_note'.tr,
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final title = titleController.text.trim();
                final content = contentController.text.trim();
                if (title.isEmpty && content.isEmpty) {
                  noteController.noteError.value = 'note_empty'.tr;
                  loggerService.warning(
                    'Note not saved: Title and content empty',
                  );
                  return;
                }

                final finalTitle = title.isNotEmpty
                    ? title
                    : (note == null ? 'new_note'.tr : 'untitled_note'.tr);
                final encryptedContent = authController.isAuthenticated.value
                    ? noteController.cipherService.encryptText(
                        content,
                        authController.getMasterPin() ?? '',
                      )
                    : '';

                noteController
                    .saveImage(noteController.pickedImage.value)
                    .then((savedPath) {
                      if (note == null) {
                        final newNote = Note(
                          id: DateTime.now().toIso8601String(),
                          title: finalTitle,
                          folder: noteController.selectedFolder.value,
                          encryptedContent: encryptedContent,
                          lastModified: DateTime.now(),
                          imagePath: savedPath,
                        );
                        noteController.addNote(newNote);
                        loggerService.debug('New note saved: ${newNote.title}');
                      } else {
                        final updatedNote = Note(
                          id: note!.id,
                          title: finalTitle,
                          folder: noteController.selectedFolder.value,
                          lastModified: DateTime.now(),
                          encryptedContent: encryptedContent,
                          imagePath: savedPath ?? note!.imagePath,
                        );
                        noteController.updateNote(updatedNote);
                        loggerService.debug(
                          'Note updated: ${updatedNote.title}',
                        );
                      }
                      Get.back();
                    })
                    .catchError((e) {
                      noteController.noteError.value = 'note_save_error'.tr;
                      loggerService.error('Error saving note', error: e);
                    });
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: titleController,
                labelText: 'title'.tr,
                hintText: 'title_hint'.tr,
                prefixIcon: Icons.title_rounded,
                maxLength: 20,
                validator: (value) {
                  if (value != null && value.trim().length > 20) {
                    return 'title_length'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Obx(
                () => DropdownButtonFormField<String>(
                  value: noteController.selectedFolder.value,
                  decoration: InputDecoration(
                    labelText: 'folder'.tr,
                    hintText: 'folder_hint'.tr,
                    prefixIcon: const Icon(Icons.folder_rounded),
                  ),
                  items: folders.map((folder) {
                    return DropdownMenuItem(
                      value: folder,
                      child: Text(folder.tr),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      noteController.selectedFolder.value = value;
                      loggerService.debug('Selected folder: $value');
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: contentController,
                labelText: 'content'.tr,
                hintText: 'content_hint'.tr,
                prefixIcon: Icons.description_rounded,
                maxLength: 300,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 16),
              Obx(() {
                loggerService.debug(
                  'Obx rebuild: ${noteController.pickedImage.value?.path}',
                ); // Debug
                final imagePath =
                    noteController.pickedImage.value?.path ??
                    noteController.imagePath.value;
                return imagePath != null && File(imagePath).existsSync()
                    ? GestureDetector(
                        onTap: () {
                          Get.to(() => FullImageScreen(imagePath: imagePath));
                          loggerService.debug(
                            'Opened full image view for: $imagePath',
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(imagePath),
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              loggerService.debug('Image load error: $error');
                              return const Icon(
                                Icons.broken_image_rounded,
                                size: 200,
                              );
                            },
                          ),
                        ),
                      )
                    : Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: Center(child: Text('No image selected'.tr)),
                      );
              }),
              const SizedBox(height: 16),
              Obx(
                () => noteController.noteError.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Text(
                          noteController.noteError.value,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: IconButton(
                      onPressed: () async {
                        loggerService.debug('Gallery button pressed');
                        noteController.noteError.value = '';
                        final image = await noteController.pickImage(
                          ImageSource.gallery,
                        );
                        if (image != null) {
                          noteController.pickedImage.value = image;
                          noteController.imagePath.value = await noteController
                              .saveImage(image);
                          loggerService.debug(
                            'Image picked from gallery: ${noteController.imagePath.value}',
                          );
                        }
                      },
                      icon: Icon(Icons.photo),
                    ),
                  ),

                  const SizedBox(width: 10),
                  Expanded(child: IconButton(onPressed: ()async {
                    loggerService.debug('Camera button pressed');
                    noteController.noteError.value = '';
                    final image = await noteController.pickImage(
                      ImageSource.camera,
                    );
                    if (image != null) {
                      noteController.pickedImage.value = image;
                      noteController.imagePath.value = await noteController
                          .saveImage(image);
                      loggerService.debug(
                        'Image picked from camera: ${noteController.imagePath.value}',
                      );
                    }
                  }, icon: Icon(Icons.camera_alt_outlined))),
                  Expanded(
                    child: IconButton(
                      onPressed: () {
                        noteController.resetImage();
                      },
                      icon: Icon(Icons.delete_forever),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: note == null ? 'add_note'.tr : 'update_note'.tr,
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    final title = titleController.text.trim();
                    final content = contentController.text.trim();
                    if (title.isEmpty && content.isEmpty) {
                      noteController.noteError.value = 'note_empty'.tr;
                      loggerService.warning(
                        'Note not saved: Title and content empty',
                      );
                      return;
                    }

                    final finalTitle = title.isNotEmpty
                        ? title
                        : (note == null ? 'new_note'.tr : 'untitled_note'.tr);
                    final encryptedContent =
                        authController.isAuthenticated.value
                        ? noteController.cipherService.encryptText(
                            content,
                            authController.getMasterPin() ?? '',
                          )
                        : '';

                    noteController
                        .saveImage(noteController.pickedImage.value)
                        .then((savedPath) {
                          if (note == null) {
                            final newNote = Note(
                              id: DateTime.now().toIso8601String(),
                              title: finalTitle,
                              folder: noteController.selectedFolder.value,
                              encryptedContent: encryptedContent,
                              lastModified: DateTime.now(),
                              imagePath: savedPath,
                            );
                            noteController.addNote(newNote);
                            loggerService.debug(
                              'New note saved: ${newNote.title}',
                            );
                          } else {
                            final updatedNote = Note(
                              id: note!.id,
                              title: finalTitle,
                              folder: noteController.selectedFolder.value,
                              lastModified: DateTime.now(),
                              encryptedContent: encryptedContent,
                              imagePath: savedPath ?? note!.imagePath,
                            );
                            noteController.updateNote(updatedNote);
                            loggerService.debug(
                              'Note updated: ${updatedNote.title}',
                            );
                          }
                          Get.back();
                        })
                        .catchError((e) {
                          noteController.noteError.value = 'note_save_error'.tr;
                          loggerService.error('Error saving note', error: e);
                        });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}