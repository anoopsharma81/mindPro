import 'dart:io' if (dart.library.html) 'dart:io'; // Stub for web
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart' if (dart.library.html) 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/logger.dart';
import '../features/auth/auth_provider.dart';
import 'auth_service.dart';

/// Service for recording voice notes
class VoiceRecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  final AuthService _authService;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  static const int maxDurationSeconds = 180; // 3 minutes
  
  VoiceRecordingService(this._authService);
  
  /// Check if microphone permission is granted
  Future<bool> checkPermission() async {
    try {
      // Use the record package's built-in permission check as primary
      final hasPermission = await _recorder.hasPermission();
      Logger.info('Record package permission check: $hasPermission');
      
      if (hasPermission) {
        return true;
      }
      
      // If record package says no permission, try permission_handler as backup
      final status = await Permission.microphone.status;
      Logger.info('Permission handler status: $status');
      
      if (status.isGranted) {
        return true;
      }
      
      // For denied or other statuses, return false (don't request again)
      Logger.warning('Microphone permission not granted: $status');
      return false;
    } catch (e, stack) {
      Logger.error('Error checking microphone permission', e, stack);
      return false;
    }
  }
  
  /// Start recording
  /// Returns file path on mobile, null on web (use getRecordingBytes after stopping)
  Future<String?> startRecording() async {
    try {
      // Check permission using record package first
      final hasPermission = await _recorder.hasPermission();
      Logger.info('Record package permission for recording: $hasPermission');
      
      if (!hasPermission) {
        throw Exception('Microphone permission denied');
      }
      
      // Check if already recording
      if (await _recorder.isRecording()) {
        Logger.warning('Already recording');
        return null;
      }
      
      if (kIsWeb) {
        // On web, start recording (record package will handle in-memory storage)
        // Note: We still need to provide a dummy path for the API, but it won't be used
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.opus, // Opus/webm for web compatibility
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: 'web_recording.webm', // Dummy path for web, actual data is in blob
        );
        Logger.info('Web recording started (blob storage)');
        return null; // No file path on web, will get blob URL on stop
      } else {
        // On mobile, save to file
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final path = '${tempDir.path}/voice_note_$timestamp.m4a';
        
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: path,
        );
        
        Logger.info('Mobile recording started: $path');
        return path;
      }
    } catch (e, stack) {
      Logger.error('Failed to start recording', e, stack);
      rethrow;
    }
  }
  
  /// Stop recording and return the file path
  Future<String?> stopRecording() async {
    try {
      if (!await _recorder.isRecording()) {
        Logger.warning('Not recording');
        return null;
      }
      
      final path = await _recorder.stop();
      Logger.info('Recording stopped: $path');
      return path;
    } catch (e, stack) {
      Logger.error('Failed to stop recording', e, stack);
      rethrow;
    }
  }
  
  /// Get recording bytes (for web) after stopping
  /// On mobile, returns null (use file path instead)
  Future<Uint8List?> getRecordingBytes() async {
    try {
      if (!kIsWeb) {
        Logger.warning('getRecordingBytes called on mobile, use file path instead');
        return null;
      }
      
      // Note: The record package's stop() method returns the path,
      // but on web we need to get the bytes differently.
      // This is a placeholder - actual implementation depends on record package API
      Logger.warning('getRecordingBytes: record package may not expose bytes directly');
      return null;
    } catch (e, stack) {
      Logger.error('Failed to get recording bytes', e, stack);
      return null;
    }
  }
  
  /// Cancel recording and delete the file
  Future<void> cancelRecording() async {
    try {
      final path = await stopRecording();
      if (path != null && !kIsWeb) {
        try {
          final file = File(path);
          if (await file.exists()) {
            await file.delete();
            Logger.info('Recording cancelled and deleted: $path');
          }
        } catch (e) {
          Logger.warning('Could not delete file on mobile: $e');
        }
      }
    } catch (e, stack) {
      Logger.error('Failed to cancel recording', e, stack);
      rethrow;
    }
  }
  
  /// Check if currently recording
  Future<bool> isRecording() async {
    return await _recorder.isRecording();
  }
  
  /// Upload recorded audio to Firebase Storage
  /// On mobile: provide filePath
  /// On web: provide audioBytes with optional mimeType
  Future<String> uploadAudio({
    String? filePath,
    Uint8List? audioBytes,
    String? mimeType,
  }) async {
    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Not authenticated');
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      if (kIsWeb) {
        // Web upload using bytes
        if (audioBytes == null) {
          throw Exception('Audio bytes required for web upload');
        }
        
        // Detect file extension from MIME type
        String extension = 'webm';
        String detectedMimeType = mimeType ?? 'audio/webm';
        
        if (detectedMimeType.contains('mp4') || detectedMimeType.contains('m4a')) {
          extension = 'm4a';
          detectedMimeType = 'audio/mp4';
        } else if (detectedMimeType.contains('ogg')) {
          extension = 'ogg';
          detectedMimeType = 'audio/ogg';
        }
        
        final storagePath = 'users/${user.uid}/audio/voice_note_$timestamp.$extension';
        Logger.info('Uploading web audio to: $storagePath (${audioBytes.length} bytes, $detectedMimeType)');
        
        final ref = _storage.ref().child(storagePath);
        final metadata = SettableMetadata(contentType: detectedMimeType);
        final uploadTask = await ref.putData(audioBytes, metadata);
        final downloadUrl = await uploadTask.ref.getDownloadURL();
        
        Logger.info('Web audio uploaded successfully: $downloadUrl');
        return downloadUrl;
      } else {
        // Mobile upload using file path
        if (filePath == null) {
          throw Exception('File path required for mobile upload');
        }
        
        try {
          final file = File(filePath);
          if (!await file.exists()) {
            throw Exception('Audio file not found at: $filePath');
          }
          
          final storagePath = 'users/${user.uid}/audio/voice_note_$timestamp.m4a';
          Logger.info('Uploading mobile audio to: $storagePath');
          
          final ref = _storage.ref().child(storagePath);
          final uploadTask = await ref.putFile(file);
          final downloadUrl = await uploadTask.ref.getDownloadURL();
          
          Logger.info('Mobile audio uploaded successfully: $downloadUrl');
          return downloadUrl;
        } catch (e) {
          Logger.error('Mobile file upload failed', e, null);
          rethrow;
        }
      }
    } catch (e, stack) {
      Logger.error('Failed to upload audio', e, stack);
      rethrow;
    }
  }
  
  /// Delete temporary audio file (mobile only, no-op on web)
  Future<void> deleteTemporaryFile(String? filePath) async {
    if (kIsWeb || filePath == null) {
      // No-op on web (no file system)
      return;
    }
    
    try {
      // Only use File on mobile
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        Logger.info('Temporary file deleted: $filePath');
      }
    } catch (e, stack) {
      Logger.error('Failed to delete temporary file', e, stack);
      // Don't rethrow - deletion is best-effort
    }
  }
  
  /// Get audio duration in seconds
  Future<int> getAudioDuration(String filePath) async {
    try {
      // For now, return 0 and let the caller track duration
      // In a real implementation, you'd use a package like audioplayers
      // to get the actual duration from the file
      return 0;
    } catch (e, stack) {
      Logger.error('Failed to get audio duration', e, stack);
      return 0;
    }
  }
  
  /// Dispose resources
  void dispose() {
    _recorder.dispose();
  }
}

/// Provider for VoiceRecordingService
final voiceRecordingServiceProvider = Provider<VoiceRecordingService>((ref) {
  final authService = ref.watch(authServiceProvider);
  return VoiceRecordingService(authService);
});

