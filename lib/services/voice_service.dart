import 'dart:io' show Platform;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _speechEnabled = false;
  bool isTtsEnabled = true;

  /// When true, attempts ElevenLabs human voice via the Go backend (/api/v1/tts)
  /// and automatically falls back to on-device flutter_tts if unavailable.
  bool useHumanVoice = true;

  /// Optional callback wired by MotorProvider to fetch MP3 bytes from /api/v1/tts.
  Future<Uint8List?> Function(String text, String languageCode)? cloudTtsFetcher;

  // Speech rate tuned for natural, clear comprehension (default: 0.48)
  double _ttsSpeechRate = 0.48;
  double get ttsSpeechRate => _ttsSpeechRate;

  void setTtsRate(double rate) {
    _ttsSpeechRate = rate.clamp(0.20, 0.80);
    _tts.setSpeechRate(effectiveSpeechRate);
  }

  /// Platform-adjusted speech rate:
  /// On iOS, 0.5 is default normal speed, so ~0.38-0.40 produces calm, broadcast-clear speech.
  /// On Android, 1.0 is default normal speed, so ~0.44 produces slow, clear syllable enunciation.
  double get effectiveSpeechRate {
    if (!kIsWeb && Platform.isIOS) {
      return (_ttsSpeechRate * 0.88).clamp(0.25, 0.60);
    }
    return _ttsSpeechRate.clamp(0.25, 0.75);
  }

  // Guard against concurrent asynchronous platform channel transitions
  bool _isTransitioning = false;
  Function(String status)? onStatusCallback;
  Function(String error)? onErrorCallback;

  bool get isSpeechEnabled => _speechEnabled;
  bool get isListening => _speech.isListening;
  bool get isTransitioning => _isTransitioning;

  Future<void> init() async {
    try {
      _speechEnabled = await _speech.initialize(
        options: [
          SpeechToText.androidAlwaysUseStop,
          SpeechToText.androidIntentLookup,
        ],
        onError: (err) {
          debugPrint('STT Error: ${err.errorMsg} (permanent: ${err.permanent})');
          _isTransitioning = false;
          if (onErrorCallback != null) {
            onErrorCallback!(err.errorMsg);
          }
        },
        onStatus: (status) {
          debugPrint('STT Status: $status');
          if (status == 'notListening' || status == 'done') {
            _isTransitioning = false;
          }
          if (onStatusCallback != null) {
            onStatusCallback!(status);
          }
        },
      );
    } catch (e) {
      debugPrint('STT Initialization error: $e');
      _speechEnabled = false;
      _isTransitioning = false;
    }

    try {
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0); // 100% full volume for public / outdoor hearing
      await _tts.setSpeechRate(effectiveSpeechRate); // Calm, slow broadcast rate

      if (!kIsWeb && Platform.isIOS) {
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [
            IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
            IosTextToSpeechAudioCategoryOptions.duckOthers,
          ],
          IosTextToSpeechAudioMode.defaultMode,
        );
      }
    } catch (e) {
      debugPrint('TTS Initialization error: $e');
    }
  }

  // Stop any active text-to-speech or cloud audio output immediately
  Future<void> stopTts() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    }
  }

  /// Start listening with robust parameters:
  /// - ListenMode.dictation prevents premature word cutting
  /// - pauseFor (2500ms) allows natural cadence between words in Marathi/Hindi
  /// - listenFor (30s) gives sufficient time for full commands
  /// - onPartialResult provides live UI feedback without prematurely submitting
  /// - onFinalResult is invoked when the full sentence is completed
  Future<void> startListening({
    Function(String recognizedWords)? onResult,
    Function(String partialWords)? onPartialResult,
    Function(String finalWords)? onFinalResult,
    Function(String status)? onStatus,
    Function(String error)? onError,
    String localeId = 'mr_IN',
  }) async {
    // Prevent overlapping platform calls
    if (_isTransitioning) {
      debugPrint('VoiceService: Ignoring startListening because a transition is already in progress');
      return;
    }

    if (_speech.isListening) {
      debugPrint('VoiceService: Already listening');
      return;
    }

    _isTransitioning = true;
    onStatusCallback = onStatus;
    onErrorCallback = onError;

    // Immediately stop TTS so speaker does not interfere with the microphone
    await stopTts();

    if (!_speechEnabled) {
      await init();
      if (!_speechEnabled) {
        _isTransitioning = false;
        if (onError != null) {
          onError('Microphone not available');
        }
        return;
      }
    }

    try {
      await _speech.listen(
        onResult: (result) {
          final words = result.recognizedWords;
          if (result.finalResult) {
            if (onFinalResult != null) {
              onFinalResult(words);
            } else if (onResult != null) {
              onResult(words);
            }
          } else {
            // Streaming partial result for real-time visual feedback
            if (onPartialResult != null) {
              onPartialResult(words);
            }
          }
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation, // Dictation allows full phrases and sentences
          partialResults: true,
          cancelOnError: false,
          pauseFor: const Duration(milliseconds: 2500), // Comfortable 2.5s pause tolerance
          listenFor: const Duration(seconds: 30),
          localeId: localeId,
          contextualPhrases: const [
            'मोटर चालू करा',
            'मोटर बंद करा',
            'मोटर चालू कर',
            'मोटर बंद कर',
            'पाणी',
            'वीज',
            'लाइट',
            'start motor',
            'stop motor',
            'check power',
            'check water',
          ],
        ),
      );

      _isTransitioning = false;
    } catch (e) {
      debugPrint('Error starting listening: $e');
      _isTransitioning = false;
      if (onError != null) {
        onError(e.toString());
      }
    }
  }

  Future<void> stopListening() async {
    if (_isTransitioning && !_speech.isListening) {
      return;
    }

    _isTransitioning = true;
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } catch (e) {
      debugPrint('Error stopping listening: $e');
    } finally {
      _isTransitioning = false;
    }
  }

  Future<void> cancelListening() async {
    _isTransitioning = true;
    try {
      if (_speech.isListening) {
        await _speech.cancel();
      }
    } catch (e) {
      debugPrint('Error cancelling listening: $e');
    } finally {
      _isTransitioning = false;
    }
  }

  /// Speak assistant reply in user's detected language at calm, clear public-announcement pace
  Future<void> speakReply(String text, String languageCode) async {
    if (!isTtsEnabled || text.trim().isEmpty) return;

    // Ensure STT is stopped before TTS speaks to prevent feedback loop
    if (_speech.isListening) {
      await stopListening();
    }

    String ttsLocale;
    switch (languageCode.toLowerCase()) {
      case 'mr':
      case 'mr-rom':
      case 'marathi':
        ttsLocale = 'mr-IN'; // Marathi
        break;
      case 'hi':
      case 'hi-rom':
      case 'hindi':
        ttsLocale = 'hi-IN'; // Hindi
        break;
      default:
        ttsLocale = 'en-IN'; // English
    }

    try {
      final cleanText = _cleanTextForSpeech(text, ttsLocale);

      // 1. Prefer natural ElevenLabs human voice via Go backend when available
      if (useHumanVoice && cloudTtsFetcher != null) {
        final mp3Bytes = await cloudTtsFetcher!(cleanText, ttsLocale);
        if (mp3Bytes != null && mp3Bytes.isNotEmpty) {
          await stopTts();
          await _audioPlayer.setVolume(1.0);
          await _audioPlayer.play(BytesSource(mp3Bytes));
          return;
        }
      }

      // 2. Graceful fallback to on-device flutter_tts
      await _tts.setLanguage(ttsLocale);
      await _tts.setVolume(1.0); // Full volume for public hearing
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(effectiveSpeechRate);

      await _tts.speak(cleanText);
    } catch (e) {
      debugPrint('Error speaking reply: $e');
    }
  }

  /// Cleans and formats speech text for optimal audio comprehension:
  /// - Strips emojis
  /// - In Marathi/Hindi, removes English parenthetical phrases like "(Motor Started)" or "(Power cut)"
  ///   so the TTS engine doesn't rush through English phonetics or stutter
  /// - Replaces separators with natural speech pauses
  String _cleanTextForSpeech(String rawText, String ttsLocale) {
    String text = rawText;
    // Strip emojis
    text = text.replaceAll(
      RegExp(
        r'[\u{1F600}-\u{1F64F}|\u{1F300}-\u{1F5FF}|\u{1F680}-\u{1F6FF}|\u{1F1E0}-\u{1F1FF}|\u{2600}-\u{26FF}|\u{2700}-\u{27BF}]',
        unicode: true,
      ),
      '',
    );

    // If speaking Marathi or Hindi, strip English parenthetical translations
    if (ttsLocale.startsWith('mr') || ttsLocale.startsWith('hi')) {
      text = text.replaceAll(RegExp(r'\([a-zA-Z0-9\s-]+\)'), '');
      text = text.replaceAll('·', ',');
      text = text.replaceAll('/', ' किंवा ');
    }
    return text.trim();
  }
}
