import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

class FileService {
  static Future<String?> saveFileToDownloads(
      Uint8List fileBytes,
      String fileName,
      ) async {
    try {
      print('=== Starting file save process ===');
      print('File name: $fileName');
      print('File size: ${fileBytes.length} bytes');

      if (fileBytes.isEmpty) {
        print('ERROR: File bytes are empty');
        return null;
      }

      // For Android emulator, use the standard Downloads path
      String downloadsPath = '/storage/emulated/0/Download/DocScanner';
      Directory downloadsDir = Directory(downloadsPath);

      print('Target directory: $downloadsPath');

      // Create DocScanner directory if it doesn't exist
      if (!await downloadsDir.exists()) {
        print('Creating DocScanner directory...');
        try {
          await downloadsDir.create(recursive: true);
          print('Directory created successfully');
        } catch (e) {
          print('Error creating directory: $e');
          return null;
        }
      } else {
        print('DocScanner directory already exists');
      }

      // Create unique filename if file already exists
      String finalFileName = fileName;
      File file = File('$downloadsPath/$finalFileName');
      int counter = 1;

      while (await file.exists()) {
        String nameWithoutExt = fileName.replaceAll('.pdf', '');
        finalFileName = '${nameWithoutExt}_$counter.pdf';
        file = File('$downloadsPath/$finalFileName');
        counter++;
        print('File exists, trying: $finalFileName');
      }

      print('Final file path: ${file.path}');

      // Write the file
      print('Writing file...');
      await file.writeAsBytes(fileBytes);
      print('File written successfully');

      // Verify file was created and has correct size
      if (await file.exists()) {
        var fileSize = await file.length();
        print('File verification successful:');
        print('- File exists: true');
        print('- File size: $fileSize bytes');
        print('- Expected size: ${fileBytes.length} bytes');

        if (fileSize == fileBytes.length) {
          print('✅ File saved successfully to: ${file.path}');
          return file.path;
        } else {
          print('❌ File size mismatch!');
          return null;
        }
      } else {
        print('❌ File verification failed - File does not exist');
        return null;
      }

    } catch (e, stackTrace) {
      print('❌ Error saving file: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  static String getDownloadsPath() {
    return '/storage/emulated/0/Download/DocScanner/';
  }
}