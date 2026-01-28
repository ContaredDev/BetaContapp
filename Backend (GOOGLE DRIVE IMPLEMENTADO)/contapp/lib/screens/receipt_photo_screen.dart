import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../providers/photo_provider.dart';
import '../providers/receipt_provider.dart';

class ReceiptPhotoScreen extends StatefulWidget {
  @override
  _ReceiptPhotoScreenState createState() => _ReceiptPhotoScreenState();
}

class _ReceiptPhotoScreenState extends State<ReceiptPhotoScreen> {
  File? _image;

  bool get isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  Future<void> _pickImage() async {
    if (isDesktop) {
      // 🖥️ Desktop: usar file picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _image = File(result.files.single.path!);
        });
      }
    } else {
      // 📱 Mobile: usar cámara
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        setState(() => _image = File(picked.path));
      }
    }
  }

  Future<void> _upload(BuildContext context) async {
    if (_image == null) return;

    final photoProvider =
        Provider.of<PhotoUploadProvider>(context, listen: false);
    final receiptProvider =
        Provider.of<ReceiptProvider>(context, listen: false);

    final url = await photoProvider.uploadReceiptPhoto(_image!);

    if (url != null) {
      final created = await receiptProvider.createReceiptWithPhotoUrl(url);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created
                ? "✅ Factura creada exitosamente"
                : "❌ Falló la creación de la factura",
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Falló la subida de la imagen")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<PhotoUploadProvider>(context).isUploading;

    return Scaffold(
      appBar: AppBar(title: Text("Subir Foto de Gasto")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _image == null
                ? Text("No se ha seleccionado ninguna imagen.")
                : Image.file(_image!, height: 250),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: Icon(Icons.camera_alt),
              label: Text(isDesktop ? "Seleccionar Imagen" : "Tomar Foto"),
            ),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: () => _upload(context),
                    icon: Icon(Icons.upload),
                    label: Text("Subir Gasto"),
                  ),
          ],
        ),
      ),
    );
  }
}
