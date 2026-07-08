import 'dart:io';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:appare/common_files/colors/app_colors.dart';

class ImagePickerUtil {
  /// Shows a bottom sheet with Camera / Gallery / Scanner options
  static Future<File?> pickImage(BuildContext context) async {
    return showModalBottomSheet<File?>(
      context: context,
      backgroundColor: AppColors.newBlue,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Add Photo',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              _tile(ctx, Icons.camera_alt_outlined, 'Take Photo', () async {
                final file = await _pickFromCamera();
                if (ctx.mounted) Navigator.pop(ctx, file);
              }),
              _tile(ctx, Icons.photo_library_outlined, 'Choose from Gallery',
                  () async {
                final file = await _pickFromGallery();
                if (ctx.mounted) Navigator.pop(ctx, file);
              }),
              _tile(ctx, Icons.document_scanner_outlined, 'Scan Document',
                  () async {
                final file = await _scanDocument();
                if (ctx.mounted) Navigator.pop(ctx, file);
              }),
              _tile(ctx, Icons.close, 'Cancel',
                  () => Navigator.pop(ctx, null)),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _tile(BuildContext ctx, IconData icon, String label,
      VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.goldish),
      title: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600)),
      onTap: onTap,
    );
  }

  static Future<File?> _pickFromCamera() async {
    try {
      final x = await ImagePicker()
          .pickImage(source: ImageSource.camera, imageQuality: 80);
      return x != null ? File(x.path) : null;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _pickFromGallery() async {
    try {
      final x = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 80);
      return x != null ? File(x.path) : null;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _scanDocument() async {
    try {
      final pictures = await CunningDocumentScanner.getPictures();
      if (pictures != null && pictures.isNotEmpty) {
        return File(pictures.first);
      }
    } catch (_) {}
    return null;
  }
}
