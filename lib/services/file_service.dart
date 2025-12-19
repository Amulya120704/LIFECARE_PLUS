import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart' as pw;

class FileService {
  static final FileService _instance = FileService._internal();
  factory FileService() => _instance;
  FileService._internal();

  final List<HealthRecord> _records = [];

  List<HealthRecord> get records => _records;

  Future<String> getDocumentsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final healthRecordsDir = Directory('${directory.path}/health_records');
    if (!await healthRecordsDir.exists()) {
      await healthRecordsDir.create(recursive: true);
    }
    return healthRecordsDir.path;
  }

  Future<HealthRecord?> pickAndSaveFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'doc', 'txt'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;

        // Get the documents directory
        String documentsPath = await getDocumentsDirectory();

        // Create a unique filename
        String fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
        String filePath = '$documentsPath/$fileName';

        // Copy the file to our app directory
        if (file.bytes != null) {
          File savedFile = File(filePath);
          await savedFile.writeAsBytes(file.bytes!);

          // Create health record entry
          HealthRecord record = HealthRecord(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _getFileDisplayName(file.name),
            fileName: fileName,
            filePath: filePath,
            fileType: _getFileType(file.name),
            uploadDate: DateTime.now(),
            fileSize: file.size,
          );

          _records.add(record);
          await _saveRecordsToFile();

          return record;
        }
      }
      return null;
    } catch (e) {
      print('Error picking file: $e');
      return null;
    }
  }

  String _getFileDisplayName(String fileName) {
    String nameWithoutExtension = fileName.split('.').first;
    return nameWithoutExtension.replaceAll('_', ' ').replaceAll('-', ' ');
  }

  String _getFileType(String fileName) {
    String extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return 'PDF Document';
      case 'docx':
      case 'doc':
        return 'Word Document';
      case 'txt':
        return 'Text Document';
      default:
        return 'Document';
    }
  }

  Future<void> openFile(HealthRecord record) async {
    try {
      final result = await OpenFile.open(record.filePath);
      if (result.type != ResultType.done) {
        print('Error opening file: ${result.message}');
      }
    } catch (e) {
      print('Error opening file: $e');
    }
  }

  Future<void> deleteRecord(HealthRecord record) async {
    try {
      // Delete the physical file
      File file = File(record.filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Remove from records list
      _records.removeWhere((r) => r.id == record.id);
      await _saveRecordsToFile();
    } catch (e) {
      print('Error deleting record: $e');
    }
  }

  Future<void> _saveRecordsToFile() async {
    try {
      String documentsPath = await getDocumentsDirectory();
      String recordsFilePath = '$documentsPath/records.json';

      // Convert records to JSON and save
      String jsonData = _records.map((record) => record.toJson()).join(',');
      String fullJsonData = '[$jsonData]';

      File recordsFile = File(recordsFilePath);
      await recordsFile.writeAsString(fullJsonData);
    } catch (e) {
      print('Error saving records: $e');
    }
  }

  Future<void> loadRecords() async {
    try {
      String documentsPath = await getDocumentsDirectory();
      String recordsFilePath = '$documentsPath/records.json';

      File recordsFile = File(recordsFilePath);
      if (await recordsFile.exists()) {
        // Read and parse JSON to load records
        // For now, we'll keep the in-memory list
      }
    } catch (e) {
      print('Error loading records: $e');
    }
  }

  Future<void> exportRecordAsPdf(HealthRecord record) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    'Health Record',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text('Title: ${record.title}'),
                pw.SizedBox(height: 10),
                pw.Text('File Type: ${record.fileType}'),
                pw.SizedBox(height: 10),
                pw.Text('Upload Date: ${_formatDate(record.uploadDate)}'),
                pw.SizedBox(height: 10),
                pw.Text('File Size: ${_formatFileSize(record.fileSize)}'),
                pw.SizedBox(height: 20),
                pw.Text(
                  'This document contains important health information. Please keep it secure.',
                  style: pw.TextStyle(
                      fontSize: 12, fontStyle: pw.FontStyle.italic),
                ),
              ],
            );
          },
        ),
      );

      String documentsPath = await getDocumentsDirectory();
      String pdfPath = '$documentsPath/${record.title}_summary.pdf';
      File pdfFile = File(pdfPath);
      await pdfFile.writeAsBytes(await pdf.save());

      // Open the generated PDF
      await OpenFile.open(pdfPath);
    } catch (e) {
      print('Error creating PDF: $e');
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class HealthRecord {
  final String id;
  final String title;
  final String fileName;
  final String filePath;
  final String fileType;
  final DateTime uploadDate;
  final int fileSize;

  HealthRecord({
    required this.id,
    required this.title,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.uploadDate,
    required this.fileSize,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'fileName': fileName,
      'filePath': filePath,
      'fileType': fileType,
      'uploadDate': uploadDate.toIso8601String(),
      'fileSize': fileSize,
    };
  }

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'],
      title: json['title'],
      fileName: json['fileName'],
      filePath: json['filePath'],
      fileType: json['fileType'],
      uploadDate: DateTime.parse(json['uploadDate']),
      fileSize: json['fileSize'],
    );
  }
}
