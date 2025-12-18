import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../core/logger.dart';
import '../features/auth/auth_provider.dart';
import 'auth_service.dart';
import 'api_service.dart';

/// Response from AI extraction API
class ExtractionResult {
  final String title;
  final String what;
  final String soWhat;
  final String nowWhat;
  final List<String> tags;
  final List<int> suggestedDomains;
  final double confidence;
  final String? extractedText;

  ExtractionResult({
    required this.title,
    required this.what,
    required this.soWhat,
    required this.nowWhat,
    required this.tags,
    required this.suggestedDomains,
    required this.confidence,
    this.extractedText,
  });

  factory ExtractionResult.fromJson(Map<String, dynamic> json) {
    // Safely convert reflection data
    final reflectionData = json['reflection'];
    final reflection = reflectionData is Map
        ? Map<String, dynamic>.from(reflectionData)
        : <String, dynamic>{};
    
    // Safely convert metadata
    final metadataData = json['metadata'];
    final metadata = metadataData is Map
        ? Map<String, dynamic>.from(metadataData)
        : null;
    
    return ExtractionResult(
      title: reflection['title'] as String? ?? 'Untitled Reflection',
      what: reflection['what'] as String? ?? '',
      soWhat: reflection['soWhat'] as String? ?? '',
      nowWhat: reflection['nowWhat'] as String? ?? '',
      tags: (reflection['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      suggestedDomains: (reflection['suggestedDomains'] as List<dynamic>?)?.cast<int>() ?? [],
      confidence: (reflection['confidence'] as num?)?.toDouble() ?? 0.0,
      extractedText: metadata?['extractedText'] as String?,
    );
  }
}

/// Service for handling document/photo extraction and AI generation
class DocumentExtractionService {
  final AuthService _authService;
  final ApiService _apiService;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  DocumentExtractionService(this._authService, this._apiService);

  /// Upload file to Firebase Storage and return URL
  Future<String> _uploadFile(File file, String sourceType) async {
    final user = _authService.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = file.path.split('.').last;
    final path = 'users/${user.uid}/extractions/$sourceType-$timestamp.$extension';

    // Get file size for timeout calculation
    final fileSize = await file.length();
    final fileSizeKB = fileSize / 1024;
    Logger.info('Uploading file to: $path (${fileSizeKB.toStringAsFixed(1)}KB)');
    
    final ref = _storage.ref().child(path);
    
    // Calculate timeout based on file size and platform
    // Web uploads are typically slower, so use longer timeouts
    final baseTimeout = kIsWeb ? 60 : 30; // Web gets 60s base, mobile gets 30s
    final timeoutSeconds = (baseTimeout + (fileSizeKB / 50)).round().clamp(baseTimeout, 180);
    Logger.info('Upload timeout set to: $timeoutSeconds seconds for ${fileSizeKB.toStringAsFixed(1)}KB file (${kIsWeb ? "web" : "mobile"})');
    
    try {
      // Set content type based on file extension to ensure proper MIME type detection
      final extension = file.path.split('.').last.toLowerCase();
      final contentType = _getContentType(extension);
      final metadata = SettableMetadata(contentType: contentType);
      
      final uploadTask = ref.putFile(file, metadata);
      
      // Wait with timeout (dynamic based on file size)
      final snapshot = await uploadTask.timeout(
        Duration(seconds: timeoutSeconds),
        onTimeout: () {
          Logger.warning('Upload timed out after $timeoutSeconds seconds');
          uploadTask.cancel();
          throw Exception(
            'Upload timed out after $timeoutSeconds seconds. '
            'This may be due to:\n'
            '• Slow internet connection\n'
            '• Large file size (${fileSizeKB.toStringAsFixed(1)}KB)\n'
            '• Network issues\n\n'
            'Please check your connection and try again with a smaller file if the problem persists.'
          );
        },
      );
      
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      Logger.info('File uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      // If it's already our timeout exception, rethrow it
      if (e.toString().contains('timed out')) {
        rethrow;
      }
      // Otherwise, wrap it with more context
      Logger.error('Upload failed', e);
      final errorStr = e.toString().toLowerCase();
      
      // Check for Firebase Storage configuration issues
      if (errorStr.contains('storage') && 
          (errorStr.contains('not enabled') || 
           errorStr.contains('retry-limit') ||
           errorStr.contains('permission'))) {
        throw Exception(
          'Firebase Storage is not properly configured.\n\n'
          'Please verify:\n'
          '1. Go to Firebase Console → Storage\n'
          '2. Click "Get Started" if Storage is not enabled\n'
          '3. Deploy storage rules: firebase deploy --only storage\n\n'
          'For now, you can create reflections manually.'
        );
      }
      
      throw Exception(
        'Failed to upload file: ${e.toString()}\n\n'
        'Please check your internet connection and try again.'
      );
    }
  }

  /// Upload bytes to Firebase Storage and return URL (for web compatibility)
  Future<String> _uploadBytes(Uint8List bytes, String sourceType, String extension) async {
    final user = _authService.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = 'users/${user.uid}/extractions/$sourceType-$timestamp.$extension';

    Logger.info('Uploading bytes to: $path (${bytes.length} bytes)');
    
    final ref = _storage.ref().child(path);
    
    // Calculate timeout based on file size and platform
    // Web uploads are typically slower, so use longer timeouts
    final fileSizeKB = bytes.length / 1024;
    final baseTimeout = kIsWeb ? 60 : 30; // Web gets 60s base, mobile gets 30s
    final timeoutSeconds = (baseTimeout + (fileSizeKB / 50)).round().clamp(baseTimeout, 180);
    Logger.info('Upload timeout set to: $timeoutSeconds seconds for ${fileSizeKB.toStringAsFixed(1)}KB file (${kIsWeb ? "web" : "mobile"})');
    
    final metadata = SettableMetadata(
      contentType: _getContentType(extension),
      customMetadata: {
        'uploadedAt': timestamp.toString(),
        'fileSize': bytes.length.toString(),
      },
    );
    
    // Upload with dynamic timeout based on file size
    final uploadTask = ref.putData(bytes, metadata);
    
    // Monitor upload progress
    uploadTask.snapshotEvents.listen((snapshot) {
      final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
      Logger.info('Upload progress: ${progress.toStringAsFixed(1)}% (${(snapshot.bytesTransferred / 1024).toStringAsFixed(1)}KB / ${(snapshot.totalBytes / 1024).toStringAsFixed(1)}KB)');
    });
    
    // Wait with timeout (dynamic based on file size)
    try {
      final snapshot = await uploadTask.timeout(
        Duration(seconds: timeoutSeconds),
        onTimeout: () {
          Logger.warning('Upload timed out after $timeoutSeconds seconds');
          Logger.warning('Upload may not have started or is stuck. Check Firebase Storage configuration.');
          uploadTask.cancel();
          throw Exception(
            'Upload timed out after $timeoutSeconds seconds. '
            'This may be due to:\n'
            '• Firebase Storage not properly configured\n'
            '• Slow internet connection\n'
            '• Large file size (${fileSizeKB.toStringAsFixed(1)}KB)\n'
            '• Network issues\n\n'
            'Please check:\n'
            '1. Firebase Console → Storage is enabled\n'
            '2. Your internet connection\n'
            '3. Try again with a smaller file'
          );
        },
      );
      
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      Logger.info('Bytes uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      // If it's already our timeout exception, rethrow it
      if (e.toString().contains('timed out')) {
        rethrow;
      }
      // Otherwise, wrap it with more context
      Logger.error('Upload failed', e);
      final errorStr = e.toString().toLowerCase();
      
      // Check for Firebase Storage configuration issues
      if (errorStr.contains('storage') && 
          (errorStr.contains('not enabled') || 
           errorStr.contains('retry-limit') ||
           errorStr.contains('permission'))) {
        throw Exception(
          'Firebase Storage is not properly configured.\n\n'
          'Please verify:\n'
          '1. Go to Firebase Console → Storage\n'
          '2. Click "Get Started" if Storage is not enabled\n'
          '3. Deploy storage rules: firebase deploy --only storage\n\n'
          'For now, you can create reflections manually.'
        );
      }
      
      throw Exception(
        'Failed to upload file: ${e.toString()}\n\n'
        'Please check your internet connection and try again.'
      );
    }
  }
  
  /// Get content type from file extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return 'application/octet-stream';
    }
  }

  /// Extract reflection from photo
  Future<ExtractionResult> extractFromPhoto(File photoFile) async {
    try {
      Logger.info('Starting photo extraction');
      
      // Upload photo to Firebase Storage
      final photoUrl = await _uploadFile(photoFile, 'photo');
      
      // Determine MIME type from file extension
      final extension = photoFile.path.split('.').last.toLowerCase();
      final mimeType = _getMimeType(extension);
      
      // Call backend API for extraction
      final result = await _apiService.extractFromDocument(
        photoUrl: photoUrl,
        source: 'photo',
        mimeType: mimeType,
      );

      Logger.info('Photo extraction successful');
      return ExtractionResult.fromJson(result);
    } catch (e, stack) {
      Logger.error('Photo extraction failed', e, stack);
      rethrow;
    }
  }

  /// Extract reflection from photo bytes (for web)
  Future<ExtractionResult> extractFromPhotoBytes(Uint8List bytes, String filename) async {
    try {
      Logger.info('Starting photo extraction from bytes');
      
      // Determine extension from filename
      final extension = filename.split('.').last.toLowerCase();
      
      // Upload photo bytes to Firebase Storage
      final photoUrl = await _uploadBytes(bytes, 'photo', extension);
      
      // Call backend API for extraction
      final result = await _apiService.extractFromDocument(
        photoUrl: photoUrl,
        source: 'photo',
        mimeType: 'image/$extension',
      );

      Logger.info('Photo extraction from bytes successful');
      return ExtractionResult.fromJson(result);
    } catch (e, stack) {
      Logger.error('Photo extraction from bytes failed', e, stack);
      rethrow;
    }
  }

  /// Extract reflection from document (PDF, Word, etc.)
  Future<ExtractionResult> extractFromDocument(File documentFile) async {
    try {
      Logger.info('Starting document extraction');
      
      // Upload document to Firebase Storage
      final documentUrl = await _uploadFile(documentFile, 'document');
      
      // Determine MIME type
      final extension = documentFile.path.split('.').last.toLowerCase();
      final mimeType = _getMimeType(extension);
      
      // Call backend API for extraction
      final result = await _apiService.extractFromDocument(
        photoUrl: documentUrl,
        source: 'document',
        mimeType: mimeType,
      );

      Logger.info('Document extraction successful');
      return ExtractionResult.fromJson(result);
    } catch (e, stack) {
      Logger.error('Document extraction failed', e, stack);
      rethrow;
    }
  }

  /// Extract reflection from document bytes (for web)
  Future<ExtractionResult> extractFromDocumentBytes(Uint8List bytes, String filename) async {
    try {
      Logger.info('Starting document extraction from bytes');
      
      // Determine extension and MIME type from filename
      final extension = filename.split('.').last.toLowerCase();
      final mimeType = _getMimeType(extension);
      
      // Upload document bytes to Firebase Storage
      final documentUrl = await _uploadBytes(bytes, 'document', extension);
      
      // Call backend API for extraction
      final result = await _apiService.extractFromDocument(
        photoUrl: documentUrl,
        source: 'document',
        mimeType: mimeType,
      );

      Logger.info('Document extraction from bytes successful');
      return ExtractionResult.fromJson(result);
    } catch (e, stack) {
      Logger.error('Document extraction from bytes failed', e, stack);
      rethrow;
    }
  }

  /// Get MIME type from file extension
  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain';
      default:
        return 'application/octet-stream';
    }
  }

  /// Delete uploaded file from Firebase Storage (cleanup)
  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
      Logger.info('File deleted: $fileUrl');
    } catch (e, stack) {
      Logger.error('Failed to delete file', e, stack);
      // Don't rethrow - deletion is best-effort
    }
  }
}

/// Provider for DocumentExtractionService
final documentExtractionServiceProvider = Provider<DocumentExtractionService>((ref) {
  final authService = ref.watch(authServiceProvider);
  final apiService = ApiService();
  return DocumentExtractionService(authService, apiService);
});

