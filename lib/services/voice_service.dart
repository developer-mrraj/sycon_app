import 'dart:convert';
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

  /// Uses the backend ElevenLabs male voice (/api/v1/tts) exclusively.
  bool useHumanVoice = true;

  /// Falls back to male-pitched on-device TTS when backend ElevenLabs is
  /// unconfigured (`ELEVENLABS_API_KEY` missing) or offline.
  bool allowDeviceTtsFallback = true;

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
      await _tts.awaitSpeakCompletion(true);
      await _tts.setPitch(0.50);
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

  /// Play raw MP3 bytes directly (instant playback from cache or backend).
  Future<void> playAudioBytes(Uint8List bytes) async {
    if (!isTtsEnabled || bytes.isEmpty) return;
    try {
      await stopTts();
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.play(BytesSource(bytes));
      await _audioPlayer.onPlayerComplete.first.timeout(
        const Duration(seconds: 15),
        onTimeout: () {},
      );
    } catch (e) {
      debugPrint('Error playing audio bytes: $e');
    }
  }

  /// Play a base64-encoded MP3 returned by /api/v1/assistant/greeting or /voice.
  Future<void> playBase64Audio(String base64Audio) async {
    if (!isTtsEnabled || base64Audio.trim().isEmpty) return;
    try {
      final bytes = base64Decode(base64Audio.trim());
      await playAudioBytes(bytes);
    } catch (e) {
      debugPrint('Error playing base64 audio: $e');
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

      // 1. Use backend ElevenLabs male voice via Go backend (with instant cache)
      if (useHumanVoice && cloudTtsFetcher != null) {
        final cacheKey = '$ttsLocale|$cleanText';
        var mp3Bytes = _ttsAudioCache[cacheKey];
        if (mp3Bytes == null) {
          mp3Bytes = await cloudTtsFetcher!(cleanText, ttsLocale);
          if (mp3Bytes != null && mp3Bytes.isNotEmpty) {
            if (_ttsAudioCache.length >= 40) {
              _ttsAudioCache.remove(_ttsAudioCache.keys.first);
            }
            _ttsAudioCache[cacheKey] = mp3Bytes;
          }
        }
        if (mp3Bytes != null && mp3Bytes.isNotEmpty) {
          await stopTts();
          await _audioPlayer.setVolume(1.0);
          await _audioPlayer.play(BytesSource(mp3Bytes));
          await _audioPlayer.onPlayerComplete.first.timeout(
            const Duration(seconds: 15),
            onTimeout: () {},
          );
          return;
        }
      }

      // 2. Do not fall back to on-device TTS unless explicitly enabled
      if (!allowDeviceTtsFallback) return;

      await _tts.setLanguage(ttsLocale);
      final foundMale = await _selectMaleVoice(ttsLocale);
      await _tts.setVolume(1.0); // Full volume for public hearing
      // On iOS/Android, if no native male voice is installed (e.g. mr-IN/hi-IN),
      // 0.50 is the minimum pitch multiplier and shifts the voice down a full octave.
      await _tts.setPitch(foundMale ? 0.72 : 0.50);
      await _tts.setSpeechRate(effectiveSpeechRate);

      await _tts.speak(cleanText);
    } catch (e) {
      debugPrint('Error speaking reply: $e');
    }
  }

  final Map<String, Map<String, String>?> _maleVoiceCache = {};
  final Map<String, Uint8List> _ttsAudioCache = {};

  Future<bool> _selectMaleVoice(String ttsLocale) async {
    try {
      if (_maleVoiceCache.containsKey(ttsLocale)) {
        final cached = _maleVoiceCache[ttsLocale];
        if (cached != null) {
          await _tts.setVoice(cached);
          return true;
        }
        return false;
      }

      final rawVoices = await _tts.getVoices;
      if (rawVoices is! List) return false;

      final langPrefix = ttsLocale.split('-').first.toLowerCase();
      const maleHints = [
        'male',
        'man',
        'rishi',
        'neel',
        'ajay',
        'madhur',
        'hemant',
        'prabhat',
        'ravi',
        'suresh',
        'aarav',
        'kabir',
        'arjun',
        'david',
        'mark',
        'george',
        'daniel',
        'alex',
        '-mrd',
        '-mre',
        '-hie',
        '-hid',
        '-end',
        '-ene',
        'in-x-mrd',
        'in-x-mre',
        'in-x-hie',
        'in-x-hid',
        'in-x-end',
        'in-x-ene',
      ];
      const femaleHints = [
        'female',
        'woman',
        'lekha',
        'ananya',
        'isha',
        'swara',
        'heera',
        'kalpana',
        'veena',
        'samantha',
        'karen',
        'zira',
        'hazel',
        '-mrb',
        '-mrc',
        '-mrf',
        '-hia',
        '-hic',
        '-ena',
        '-enc',
        'in-x-mrb',
        'in-x-mrc',
        'in-x-mrf',
        'in-x-hia',
        'in-x-hic',
        'in-x-ena',
        'in-x-enc',
      ];

      Map<String, String>? bestVoice;
      int bestScore = 0;

      for (final item in rawVoices) {
        if (item is! Map) continue;
        final name = item['name']?.toString() ?? '';
        final locale = item['locale']?.toString() ?? '';
        final gender = item['gender']?.toString().toLowerCase() ?? '';
        if (name.isEmpty || locale.isEmpty) continue;

        final locLower = locale.toLowerCase();
        if (!locLower.startsWith(langPrefix)) continue;

        int score = 0;
        if (gender == 'male') score += 100;
        if (gender == 'female') score -= 100;

        final nameLower = name.toLowerCase();
        for (final h in maleHints) {
          if (nameLower.contains(h)) score += 50;
        }
        for (final h in femaleHints) {
          if (nameLower.contains(h)) score -= 100;
        }
        if (locLower == ttsLocale.toLowerCase()) score += 10;

        if (score > bestScore) {
          bestScore = score;
          bestVoice = {'name': name, 'locale': locale};
        }
      }

      _maleVoiceCache[ttsLocale] = bestVoice;
      if (bestVoice != null) {
        await _tts.setVoice(bestVoice);
        return true;
      }
    } catch (e) {
      debugPrint('Voice selection error: $e');
    }
    return false;
  }

  /// Cleans and formats speech text for optimal audio comprehension:
  /// - Strips emojis
  /// - In Marathi/Hindi, removes English parenthetical phrases like "(Motor Started)" or "(Power cut)"
  ///   so the TTS engine doesn't rush through English phonetics or stutter
  /// - Replaces separators with natural speech pauses
  String _cleanTextForSpeech(String rawText, String ttsLocale) {
    String text = rawText;
    final isMr = ttsLocale.startsWith('mr');
    final isHi = ttsLocale.startsWith('hi');

    // Strip emojis
    text = text.replaceAll(
      RegExp(
        r'[\u{1F600}-\u{1F64F}|\u{1F300}-\u{1F5FF}|\u{1F680}-\u{1F6FF}|\u{1F1E0}-\u{1F1FF}|\u{2600}-\u{26FF}|\u{2700}-\u{27BF}]',
        unicode: true,
      ),
      '',
    );

    // Strip Markdown characters
    text = text.replaceAll('**', '');
    text = text.replaceAll('__', '');
    text = text.replaceAll('`', '');
    text = text.replaceAll(RegExp(r'[#*•~|<>{}\[\]]+'), ' ');
    text = text.replaceAll(RegExp(r'\r?\n+'), ', ');

    // Strip English parentheticals when speaking Marathi or Hindi
    if (isMr || isHi) {
      text = text.replaceAll(RegExp(r'\([a-zA-Z0-9\s\-\.]+\)'), '');
    }

    // Convert numeric ranges like 180-250 or 180V–250V into natural words (not "minus")
    text = text.replaceAllMapped(
      RegExp(r'([0-9०-९]+(?:\.[0-9०-९]+)?)\s*(?:[VvAa])?\s*[-–—]\s*([0-9०-९]+(?:\.[0-9०-९]+)?)'),
      (m) => isMr
          ? '${m.group(1)} ते ${m.group(2)}'
          : (isHi ? '${m.group(1)} से ${m.group(2)}' : '${m.group(1)} to ${m.group(2)}'),
    );

    // Convert fractions like 2/3 or 3/3 into natural words (not "slash/divided by")
    text = text.replaceAllMapped(
      RegExp(r'([0-9०-९]+)\s*/\s*([0-9०-९]+)'),
      (m) => isMr
          ? '${m.group(2)} पैकी ${m.group(1)}'
          : (isHi
              ? '${m.group(2)} में से ${m.group(1)}'
              : '${m.group(1)} out of ${m.group(2)}'),
    );

    // Convert units and symbols into natural spoken words
    text = text.replaceAll(
      RegExp(r'°\s*[Cc]'),
      isMr ? ' अंश सेल्सिअस' : (isHi ? ' डिग्री सेल्सियस' : ' degrees Celsius'),
    );
    text = text.replaceAll(
      RegExp(r'°\s*[Ff]'),
      isMr ? ' अंश फॅरेनहाइट' : (isHi ? ' डिग्री फ़ारेनहाइट' : ' degrees Fahrenheit'),
    );
    text = text.replaceAll('°', isMr ? ' अंश ' : (isHi ? ' डिग्री ' : ' degrees '));
    text = text.replaceAll(
      '%',
      isMr ? ' टक्के' : (isHi ? ' प्रतिशत' : ' percent'),
    );

    text = text.replaceAllMapped(
      RegExp(r'([0-9०-९]+(?:\.[0-9०-९]+)?)\s*V\b'),
      (m) => isMr
          ? '${m.group(1)} व्होल्ट'
          : (isHi ? '${m.group(1)} वोल्ट' : '${m.group(1)} volts'),
    );
    text = text.replaceAllMapped(
      RegExp(r'([0-9०-९]+(?:\.[0-9०-९]+)?)\s*A\b'),
      (m) => isMr
          ? '${m.group(1)} अँपिअर'
          : (isHi ? '${m.group(1)} एम्पीयर' : '${m.group(1)} amps'),
    );
    text = text.replaceAllMapped(
      RegExp(r'([0-9०-९]+(?:\.[0-9०-९]+)?)\s*Hz\b', caseSensitive: false),
      (m) => (isMr || isHi) ? '${m.group(1)} हर्ट्झ' : '${m.group(1)} hertz',
    );

    // Remove mathematical operators & separators so TTS never speaks "equals", "minus", "plus", "slash"
    text = text.replaceAll('=', ' ');
    text = text.replaceAll('+', ' ');
    text = text.replaceAll(':', ', ');
    text = text.replaceAll('·', ', ');
    text = text.replaceAll('/', isMr ? ' किंवा ' : (isHi ? ' या ' : ' or '));
    text = text.replaceAll(RegExp(r'\s*[-–—]+\s*'), ', ');
    text = text.replaceAll(RegExp(r'[()\\^]+'), ' ');

    text = text.replaceAll(RegExp(r',\s*,+'), ', ');
    text = text.replaceAll(RegExp(r'\s{2,}'), ' ');
    return text.trim();
  }
}
