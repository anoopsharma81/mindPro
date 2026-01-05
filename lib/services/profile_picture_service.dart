import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../core/logger.dart';
import 'auth_service.dart';

/// Service for handling profile picture uploads and deletions
class ProfilePictureService {
  final AuthService _authService;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  ProfilePictureService(this._authService);

  /// Upload profile picture from file (mobile)
  Future<String> uploadProfilePicture(File file) async {
    final user = _authService.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final path = 'users/${user.uid}/profile/picture.jpg';
    Logger.info('Uploading profile picture to: $path');

    try {
      final ref = _storage.ref().child(path);
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        cacheControl: 'public, max-age=31536000', // Cache for 1 year
      );

      final uploadTask = ref.putFile(file, metadata);
      
      // Monitor upload progress
      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        Logger.info('Profile picture upload progress: ${progress.toStringAsFixed(1)}%');
      });

      final snapshot = await uploadTask.timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          Logger.warning('Profile picture upload timed out');
          uploadTask.cancel();
          throw Exception('Upload timed out. Please check your connection and try again.');
        },
      );

      final downloadUrl = await snapshot.ref.getDownloadURL();
      Logger.info('Profile picture uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      Logger.error('Profile picture upload failed', e);
      if (e.toString().contains('timed out')) {
        rethrow;
      }
      throw Exception('Failed to upload profile picture: ${e.toString()}');
    }
  }

  /// Upload profile picture from bytes (web)
  Future<String> uploadProfilePictureBytes(Uint8List bytes, {String? format}) async {
    final user = _authService.currentUser;
    if (user == null) throw Exception('Not authenticated');

    // Determine file extension based on format
    final contentType = format ?? 'image/jpeg';
    final extension = contentType == 'image/png' ? 'png' : 
                     contentType == 'image/webp' ? 'webp' : 'jpg';
    final path = 'users/${user.uid}/profile/picture.$extension';
    
    Logger.info('Uploading profile picture bytes to: $path (${bytes.length} bytes, format: $contentType)');
    Logger.info('First 20 bytes (hex): ${bytes.take(20).map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');

    try {
      final ref = _storage.ref().child(path);
      
      // Delete old file first to avoid corrupted file issues
      try {
        await ref.delete();
        Logger.info('Deleted old profile picture before upload');
        // Small delay to ensure deletion is processed
        await Future.delayed(const Duration(milliseconds: 200));
      } catch (e) {
        // File doesn't exist, that's okay
        Logger.debug('No old profile picture to delete: $e');
      }
      
      final metadata = SettableMetadata(
        contentType: contentType,
        cacheControl: 'public, max-age=31536000',
      );

      final uploadTask = ref.putData(bytes, metadata);
      
      // Monitor upload progress
      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        Logger.info('Profile picture upload progress: ${progress.toStringAsFixed(1)}%');
      });

      final snapshot = await uploadTask.timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          Logger.warning('Profile picture upload timed out');
          uploadTask.cancel();
          throw Exception('Upload timed out. Please check your connection and try again.');
        },
      );

      final downloadUrl = await snapshot.ref.getDownloadURL();
      Logger.info('Profile picture uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      Logger.error('Profile picture upload failed', e);
      if (e.toString().contains('timed out')) {
        rethrow;
      }
      throw Exception('Failed to upload profile picture: ${e.toString()}');
    }
  }

  /// Delete profile picture
  Future<void> deleteProfilePicture() async {
    final user = _authService.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final path = 'users/${user.uid}/profile/picture.jpg';
    Logger.info('Deleting profile picture from: $path');

    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
      Logger.info('Profile picture deleted successfully');
    } catch (e) {
      Logger.error('Profile picture deletion failed', e);
      // If file doesn't exist, that's okay - consider it successful
      if (e.toString().contains('not found') || e.toString().contains('No such object')) {
        Logger.info('Profile picture not found, considering deletion successful');
        return;
      }
      throw Exception('Failed to delete profile picture: ${e.toString()}');
    }
  }

  /// Get profile picture URL (if exists)
  Future<String?> getProfilePictureUrl() async {
    final user = _authService.currentUser;
    if (user == null) return null;

    final path = 'users/${user.uid}/profile/picture.jpg';
    
    try {
      final ref = _storage.ref().child(path);
      // Try to get download URL - will throw if file doesn't exist
      return await ref.getDownloadURL();
    } catch (e) {
      // File doesn't exist, return null
      return null;
    }
  }
}
