import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:carepulseapp/loginApi.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

enum RobotState { idle, listening, thinking, speaking }

class VoiceChatPage extends StatefulWidget {
  const VoiceChatPage({super.key});

  @override
  State<VoiceChatPage> createState() => _VoiceChatPageState();
}

class _VoiceChatPageState extends State<VoiceChatPage>
    with TickerProviderStateMixin {
  // Services
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;

  // State
  RobotState _robotState = RobotState.idle;
  String _displayText = "Hi! I'm your AI assistant. Tap the mic to talk.";
  bool _isSpeechAvailable = false;

  // Animation Controllers
  late AnimationController _mouthController;
  late AnimationController _eyeBlinkController;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
    _initAnimations();
  }

  void _initAnimations() {
    _mouthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _eyeBlinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(); // Periodic blinking
  }

  Future<void> _initSpeech() async {
    _speech = stt.SpeechToText();
    try {
      bool available = await _speech.initialize(
        onStatus: (status) {
          debugPrint('STT Status: $status');
          if (status == 'notListening' && _robotState == RobotState.listening) {
            // Logic to handle auto-stop if silence
            // _stopListening();
          }
        },
        onError: (error) {
          debugPrint('STT Error: $error');
          setState(() {
            _robotState = RobotState.idle;
            _displayText = "Sorry, I didn't catch that. Try again.";
          });
        },
      );
      if (mounted) {
        setState(() => _isSpeechAvailable = available);
      }
    } catch (e) {
      debugPrint("STT Init Error: $e");
    }
  }

  Future<void> _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() {
      setState(() {
        _robotState = RobotState.speaking;
        _mouthController.repeat(reverse: true);
      });
    });

    _flutterTts.setCompletionHandler(() {
      setState(() {
        _robotState = RobotState.idle;
        _mouthController.stop();
        _mouthController.reset();
      });
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() {
        _robotState = RobotState.idle;
        _mouthController.stop();
        _mouthController.reset();
      });
    });
  }

  Future<void> _startListening() async {
    if (!_isSpeechAvailable) {
      setState(() => _displayText = "Speech recognition not available.");
      return;
    }

    await _flutterTts.stop(); // Stop speaking if currently speaking

    setState(() {
      _robotState = RobotState.listening;
      _displayText = "Listening...";
    });

    _speech.listen(
      onResult: (result) {
        setState(() {
          _displayText = result.recognizedWords;
        });
        if (result.finalResult) {
          _stopListeningAndProcess(result.recognizedWords);
        }
      },
      localeId: "en_US",
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      cancelOnError: true,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  Future<void> _stopListeningAndProcess(String text) async {
    await _speech.stop();
    if (text.isEmpty) {
      setState(() {
        _robotState = RobotState.idle;
        _displayText = "I didn't hear anything.";
      });
      return;
    }

    setState(() {
      _robotState = RobotState.thinking;
    });

    // Simulate Network Call or Real Call
    String responseText = await _fetchAIResponse(text);

    if (mounted) {
      setState(() {
        _displayText = responseText;
      });
      _speak(responseText);
    }
  }

  Future<String> _fetchAIResponse(String input) async {
    try {
      // NOTE: Using 10.0.2.2 for Android Emulator to access localhost.
      // If running on a real device, change this to your machine's LAN IP.
      final url = Uri.parse("$baseUrl/chat/");

      var request = http.MultipartRequest('POST', url);
      request.fields['text'] = input;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      print(response.body);

      if (response.statusCode == 200) {
        // Backend returns: {"reply": "..."}
        final data = jsonDecode(response.body);
        return data['reply'] ?? "I received an empty response.";
      } else {
        debugPrint("Backend Error: ${response.statusCode} - ${response.body}");
        return "I'm having trouble connecting (Error ${response.statusCode}).";
      }
    } catch (e) {
      debugPrint("Network Error: $e");
      return "I can't reach the server. Please check your connection.";
    }
  }

  Future<void> _speak(String text) async {
    await _flutterTts.speak(text);
  }

  @override
  void dispose() {
    _speech.cancel();
    _flutterTts.stop();
    _mouthController.dispose();
    _eyeBlinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C), // Dark theme
      appBar: AppBar(
        title: const Text(
          "AI Companion",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                // ROBOT HEAD
                Center(
                  child: RobotHeadWidget(
                    state: _robotState,
                    mouthAnimation: _mouthController,
                    blinkAnimation: _eyeBlinkController,
                  ),
                ),
                const SizedBox(height: 40),
                // DISPLAY TEXT
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Text(
                    _displayText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ),
                const Spacer(),
                // CONTROLS
                GestureDetector(
                  onTapDown: (_) => _startListening(),
                  onTapUp: (_) => _speech.stop(), // Optional tap behavior
                  onTap: () {
                    if (_robotState == RobotState.listening) {
                      _speech.stop();
                    } else {
                      _startListening();
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      color: _robotState == RobotState.listening
                          ? const Color(0xFFFF5252) // Red when listening
                          : const Color(0xFF00BFA5), // Teal when idle
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (_robotState == RobotState.listening
                                      ? const Color(0xFFFF5252)
                                      : const Color(0xFF00BFA5))
                                  .withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      _robotState == RobotState.listening
                          ? Icons.mic_off
                          : Icons.mic,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Tap to Speak",
                  style: TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RobotHeadWidget extends StatelessWidget {
  final RobotState state;
  final Animation<double> mouthAnimation;
  final Animation<double> blinkAnimation;

  const RobotHeadWidget({
    super.key,
    required this.state,
    required this.mouthAnimation,
    required this.blinkAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Antennas
          Positioned(
            top: 0,
            child: Container(width: 4, height: 30, color: Colors.grey),
          ),
          Positioned(
            top: -10,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color:
                    state == RobotState.thinking || state == RobotState.speaking
                    ? Colors.cyanAccent
                    : Colors.redAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color:
                        (state == RobotState.thinking
                                ? Colors.cyanAccent
                                : Colors.redAccent)
                            .withOpacity(0.6),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),

          // Head Shape
          Positioned(
            top: 30,
            child: Container(
              width: 160,
              height: 140,
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C3E),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF444460), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),

          // Face Screen
          Positioned(
            top: 45,
            child: Container(
              width: 130,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFF111111), // Black screen
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3300EFD1), // Cyan glow internal
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // L Eye
                  Positioned(left: 25, top: 25, child: _buildEye()),
                  // R Eye
                  Positioned(right: 25, top: 25, child: _buildEye()),
                  // Mouth
                  Positioned(
                    bottom: 15,
                    left: 35,
                    right: 35,
                    child: _buildMouth(),
                  ),
                ],
              ),
            ),
          ),

          // Headphones / Ears
          Positioned(
            top: 70,
            left: 0,
            child: Container(
              width: 20,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF444460),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Positioned(
            top: 70,
            right: 0,
            child: Container(
              width: 20,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF444460),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEye() {
    return AnimatedBuilder(
      animation: blinkAnimation,
      builder: (context, child) {
        // Random blinking logic driven by animation value
        double value = blinkAnimation.value;
        // We want a blink to happen effectively at certain intervals
        // Let's make it blink when value is close to 0.95-1.0
        bool isBlinking = value > 0.95;

        if (state == RobotState.thinking) {
          // Circular Loading Eye
          return Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.cyanAccent, width: 3),
            ),
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.cyanAccent,
              ),
            ),
          );
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 24,
          height: isBlinking ? 2 : 24, // Squash for blink
          decoration: BoxDecoration(
            color: Colors.cyanAccent,
            shape: BoxShape.rectangle,
            borderRadius: isBlinking
                ? BorderRadius.circular(2)
                : BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withOpacity(0.7),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMouth() {
    return AnimatedBuilder(
      animation: mouthAnimation,
      builder: (context, child) {
        double height = 2;
        if (state == RobotState.speaking) {
          // Vibrate/Open height based on animation
          height = 4 + (mouthAnimation.value * 12);
        } else if (state == RobotState.thinking) {
          height = 2; // Flat line
        } else if (state == RobotState.listening) {
          height = 6; // Slightly open in anticipation
        }

        return Center(
          child: Container(
            height: height,
            width: 60,
            decoration: BoxDecoration(
              color: Colors.cyanAccent,
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyanAccent.withOpacity(0.5),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
