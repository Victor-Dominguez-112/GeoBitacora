import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  Future<Uint8List?> takePhotoBytes() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 55,
      maxWidth: 1024,
    );
    if (photo == null) return null;
    return await photo.readAsBytes();
  }
}