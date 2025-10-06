import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../Service/CipherService.dart';
import '../../Service/DatabaseService.dart';
import '../../Service/LoggerService.dart';
import '../Model/NoteModel.dart';

class NoteController extends GetxController {
  final DatabaseService dbService = Get.find<DatabaseService>();
  final CipherService cipherService = Get.find<CipherService>();
  final LoggerService loggerService = Get.find<LoggerService>();

  var notes = <Note>[].obs;
  var noteError = ''.obs;
  var pickedImage = Rxn<XFile>();
  var imagePath = RxnString();
  var selectedFolder = 'note'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    notes.value = await dbService.getNotes();
    loggerService.debug('Loaded ${notes.length} notes');
  }

  void addNote(Note note) {
    notes.add(note);
    dbService.saveNote(note);
    loggerService.debug('Added note: ${note.title}');
  }

  void updateNote(Note updatedNote) {
    final index = notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      notes[index] = updatedNote;
      dbService.saveNote(updatedNote);
      loggerService.debug('Updated note: ${updatedNote.title}');
    }
  }

  void deleteNote(String id) {
    final note = notes.firstWhereOrNull((note) => note.id == id);
    if (note?.imagePath != null) {
      final file = File(note!.imagePath!);
      if (file.existsSync()) {
        file.deleteSync();
        loggerService.debug('Deleted image for note: ${note.title}');
      }
    }
    notes.removeWhere((note) => note.id == id);
    dbService.deleteNote(id);
    loggerService.debug('Deleted note with id: $id');
  }

  Future<XFile?> pickImage(ImageSource source) async {
    Permission permission = source == ImageSource.camera
        ? Permission.camera
        : Permission.photos;
    final status = await permission.request();

    if (status.isGranted) {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: source,
        maxHeight: 800,
        maxWidth: 800,
      );
      if (image != null) {
        print('Picked image: ${image.path}');
        return image;
      } else {
        print(
          'No image picked from ${source == ImageSource.camera ? "camera" : "gallery"}',
        );
      }
    } else if (status.isPermanentlyDenied) {
      noteError.value = 'permission_denied'.tr;
      await openAppSettings();
      print('Permission permanently denied, opened settings');
    } else {
      noteError.value =
          'Please grant ${source == ImageSource.camera ? "camera" : "gallery"} permission';
      print('Permission denied');
    }

    return null;
  }

  Future<String?> saveImage(XFile? image) async {
    if (image != null) {
      final dir = await getApplicationDocumentsDirectory();
      final newPath =
          '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(image.path).copy(newPath);
      loggerService.debug('Saved image to $newPath');
      return newPath;
    }
    return null;
  }

  void resetImage() {
    pickedImage.value = null;
    imagePath.value = null;
    print('Image reset');
  }
}