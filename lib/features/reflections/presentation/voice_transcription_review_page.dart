import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../services/voice_transcription_service.dart';
import '../../../services/voice_recording_service.dart';
import '../../../services/api_service.dart';
import '../../../core/logger.dart';
import '../../../core/design_system.dart';
import '../data/reflection_repository.dart';
import 'widgets/audio_player_widget.dart';
import '../../../shared/widgets/gradient_scaffold.dart';

/// Page for reviewing transcribed voice note
class VoiceTranscriptionReviewPage extends ConsumerStatefulWidget {
  final String? audioFilePath; // Mobile: file path
  final Uint8List? audioBytes; // Web: audio bytes
  final String? audioMimeType; // Web: MIME type (e.g., 'audio/webm')
  final int durationSeconds;
  final String? preTranscription; // Pre-transcribed text from live transcription
  
  const VoiceTranscriptionReviewPage({
    super.key,
    this.audioFilePath,
    this.audioBytes,
    this.audioMimeType,
    required this.durationSeconds,
    this.preTranscription,
  }) : assert(audioFilePath != null || audioBytes != null, 
         'Either audioFilePath or audioBytes must be provided');
  
  @override
  ConsumerState<VoiceTranscriptionReviewPage> createState() =>
      _VoiceTranscriptionReviewPageState();
}

class _VoiceTranscriptionReviewPageState
    extends ConsumerState<VoiceTranscriptionReviewPage> {
  late TextEditingController _transcriptionController;
  bool _isTranscribing = false;
  bool _isSaving = false;
  bool _isGeneratingAI = false;
  bool _keepAudio = true;
  double _confidence = 0.0;
  String _transcriptionMethod = 'whisper'; // Changed default to whisper for better quality
  String? _uploadedAudioUrl; // Cache uploaded URL to avoid double upload
  
  @override
  void initState() {
    super.initState();
    _transcriptionController = TextEditingController();
    
    // Set pre-transcription if available (from live transcription)
    if (widget.preTranscription != null && widget.preTranscription!.isNotEmpty) {
      _transcriptionController.text = widget.preTranscription!;
      _transcriptionMethod = 'local-realtime';
      _confidence = 0.8;
    }
    
    // Automatically start Whisper transcription (unless already have live transcription)
    if (widget.preTranscription == null || widget.preTranscription!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _tryWhisperAPI();
      });
    }
  }
  
  @override
  void dispose() {
    _transcriptionController.dispose();
    super.dispose();
  }
  
  
  Future<void> _tryWhisperAPI() async {
    setState(() => _isTranscribing = true);
    
    try {
      final recordingService = ref.read(voiceRecordingServiceProvider);
      final transcriptionService = ref.read(voiceTranscriptionServiceProvider);
      
      // Upload audio to Firebase Storage first (or use cached URL)
      String audioUrl;
      if (_uploadedAudioUrl != null) {
        audioUrl = _uploadedAudioUrl!;
      } else if (widget.audioBytes != null) {
        // Web: upload bytes
        audioUrl = await recordingService.uploadAudio(
          audioBytes: widget.audioBytes,
          mimeType: widget.audioMimeType,
        );
        _uploadedAudioUrl = audioUrl;
      } else if (widget.audioFilePath != null) {
        // Mobile: upload file
        audioUrl = await recordingService.uploadAudio(
          filePath: widget.audioFilePath,
        );
        _uploadedAudioUrl = audioUrl;
      } else {
        throw Exception('No audio data available');
      }
      
      // Transcribe with selected method
      final result = await transcriptionService.transcribeSmart(audioUrl, method: _transcriptionMethod);
      
      if (!mounted) return;
      setState(() {
        _transcriptionController.text = result.text;
        _confidence = result.confidence;
        _transcriptionMethod = result.method;
        _isTranscribing = false;
      });
      
      if (mounted) {
        String message;
        Color backgroundColor;
        
        if (result.method.contains('whisper')) {
          message = '✨ Whisper API transcription completed! High-quality results ready.';
          backgroundColor = Colors.green;
        } else if (result.method.contains('local')) {
          message = '✨ Local transcription completed! For better quality, try Whisper API.';
          backgroundColor = Colors.orange;
        } else {
          message = '✨ Transcription completed using ${result.method}';
          backgroundColor = Colors.green;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e, stack) {
      Logger.error('Whisper transcription failed', e, stack);
      if (!mounted) return;
      setState(() => _isTranscribing = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Whisper transcription failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _saveAsTranscription() async {
    if (_transcriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transcription is empty')),
      );
      return;
    }
    
    setState(() => _isSaving = true);
    
    try {
      final recordingService = ref.read(voiceRecordingServiceProvider);
      final repo = ref.read(reflectionRepositoryProvider);
      
      // Upload audio if user wants to keep it (or use cached URL)
      if (_keepAudio && _uploadedAudioUrl == null) {
        if (widget.audioBytes != null) {
          // Web: upload bytes
          _uploadedAudioUrl = await recordingService.uploadAudio(
            audioBytes: widget.audioBytes,
            mimeType: widget.audioMimeType,
          );
        } else if (widget.audioFilePath != null) {
          // Mobile: upload file
          _uploadedAudioUrl = await recordingService.uploadAudio(
            filePath: widget.audioFilePath,
          );
        }
      }
      
      // Create reflection with transcription as the main content
      final transcription = _transcriptionController.text.trim();
      final now = DateTime.now();
      
      // Create reflection with named parameters
      await repo.create(
        title: 'Voice Note - ${now.day}/${now.month}/${now.year}',
        what: transcription,
        soWhat: '',
        nowWhat: '',
        tags: [],
      );
      
      // Clean up temporary file (mobile only)
      if (widget.audioFilePath != null) {
        await recordingService.deleteTemporaryFile(widget.audioFilePath);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Voice note saved as reflection'),
            backgroundColor: Colors.green,
          ),
        );
        
        context.go('/reflections');
      }
    } catch (e, stack) {
      Logger.error('Failed to save transcription', e, stack);
      if (!mounted) return;
      setState(() => _isSaving = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _generateStructuredReflection() async {
    if (_transcriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transcription is empty')),
      );
      return;
    }
    
    setState(() => _isGeneratingAI = true);
    
    try {
      final apiService = ApiService();
      final repo = ref.read(reflectionRepositoryProvider);
      
      // Call AI to structure the transcription
      final structured = await apiService.structureTranscription(
        transcription: _transcriptionController.text.trim(),
      );
      
      // Create reflection with AI-structured content
      Logger.info('Creating reflection with structured content...');
      await repo.create(
        title: structured['title'] as String? ?? 'Voice Reflection',
        what: structured['what'] as String? ?? _transcriptionController.text,
        soWhat: structured['soWhat'] as String? ?? '',
        nowWhat: structured['nowWhat'] as String? ?? '',
        tags: (structured['tags'] as List?)?.cast<String>() ?? [],
        domains: (structured['suggestedDomains'] as List?)?.cast<int>(),
      );
      Logger.info('Reflection created successfully');
      
      // Clean up temporary file
      Logger.info('Cleaning up temporary file...');
      final recordingService = ref.read(voiceRecordingServiceProvider);
      if (widget.audioFilePath != null) {
        await recordingService.deleteTemporaryFile(widget.audioFilePath);
      }
      Logger.info('Temporary file cleanup completed');
      
      if (mounted) {
        setState(() => _isGeneratingAI = false);
        Logger.info('Showing success message and navigating...');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Metanoia-structured reflection created!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Logger.info('Navigating to reflections list...');
        context.go('/reflections');
        Logger.info('Navigation completed');
      }
    } catch (e, stack) {
      Logger.error('Failed to generate structured reflection', e, stack);
      if (!mounted) return;
      setState(() => _isGeneratingAI = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Review Transcription'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Clean up audio file (mobile only)
            if (widget.audioFilePath != null) {
              ref.read(voiceRecordingServiceProvider).deleteTemporaryFile(widget.audioFilePath);
            }
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Audio player
            AudioPlayerWidget(
              audioPath: widget.audioFilePath,
              audioBytes: widget.audioBytes,
              duration: widget.durationSeconds,
            ),
            const SizedBox(height: 24),
            
            // Transcription method selector - Glass-morphism card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transcription Method',
                      style: MetanoiaDesignSystem.titleSmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.semiBold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text(
                              'Local',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'On-device, basic quality',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            value: 'local',
                            groupValue: _transcriptionMethod,
                            onChanged: (value) {
                              setState(() {
                                _transcriptionMethod = value!;
                              });
                            },
                            dense: true,
                            activeColor: MetanoiaDesignSystem.primary,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text(
                              'Whisper API ⭐',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                                fontWeight: MetanoiaDesignSystem.semiBold,
                              ),
                            ),
                            subtitle: Text(
                              'Best quality, requires internet',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.success,
                                fontSize: 11,
                              ),
                            ),
                            value: 'whisper',
                            groupValue: _transcriptionMethod,
                            onChanged: (value) {
                              setState(() {
                                _transcriptionMethod = value!;
                              });
                            },
                            dense: true,
                            activeColor: MetanoiaDesignSystem.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text(
                              'Auto (Smart)',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'Local first, Whisper fallback',
                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                color: MetanoiaDesignSystem.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            value: 'auto',
                            groupValue: _transcriptionMethod,
                            onChanged: (value) {
                              setState(() {
                                _transcriptionMethod = value!;
                              });
                            },
                            dense: true,
                            activeColor: MetanoiaDesignSystem.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Confidence indicator - Glass-morphism card
            if (_confidence > 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: MetanoiaDesignSystem.info,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Confidence: ${(_confidence * 100).toStringAsFixed(0)}% ($_transcriptionMethod)',
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Transcription text
            if (_isTranscribing)
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        MetanoiaDesignSystem.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Transcribing audio...',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                  ],
                ),
              )
            else
              TextField(
                controller: _transcriptionController,
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Transcription',
                  labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  helperText: 'Edit the transcription as needed',
                  helperStyle: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                    borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                    borderSide: BorderSide(color: MetanoiaDesignSystem.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: MetanoiaDesignSystem.primary,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1), // Glass-morphism
                ),
                maxLines: 12,
                minLines: 8,
              ),
            const SizedBox(height: 16),
            
            // Try Whisper API button (if not already using Whisper)
            if (!_transcriptionMethod.contains('whisper'))
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isTranscribing ? null : () async {
                    setState(() {
                      _transcriptionMethod = 'whisper';
                      _isTranscribing = true;
                    });
                    await _tryWhisperAPI();
                  },
                  icon: Icon(
                    Icons.cloud_upload,
                    color: MetanoiaDesignSystem.primary,
                  ),
                  label: Text(
                    'Try Whisper API for Better Quality',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.primary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: MetanoiaDesignSystem.primary),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Keep audio checkbox
            CheckboxListTile(
              value: _keepAudio,
              onChanged: (value) {
                setState(() => _keepAudio = value ?? true);
              },
              title: Text(
                'Keep Audio Recording',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              subtitle: Text(
                'Attach audio file to reflection',
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: MetanoiaDesignSystem.primary,
              checkColor: MetanoiaDesignSystem.textPrimary,
            ),
            const SizedBox(height: 24),
            
            // Action buttons
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveAsTranscription,
              icon: _isSaving
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.save,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
              label: Text(
                'Save as Transcription',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: MetanoiaDesignSystem.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            
            OutlinedButton.icon(
              onPressed: _isGeneratingAI ? null : _generateStructuredReflection,
              icon: _isGeneratingAI
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          MetanoiaDesignSystem.primary,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.auto_awesome,
                      color: MetanoiaDesignSystem.primary,
                    ),
              label: Text(
                'Generate Structured Reflection',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: MetanoiaDesignSystem.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            
            OutlinedButton.icon(
              onPressed: _isTranscribing ? null : _tryWhisperAPI,
              icon: Icon(
                Icons.upgrade,
                color: MetanoiaDesignSystem.primary,
              ),
              label: Text(
                'Try Better Transcription (Whisper API)',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: MetanoiaDesignSystem.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

