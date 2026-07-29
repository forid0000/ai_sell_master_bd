import 'package:flutter/material.dart';

class AiVoiceAssistantScreen extends StatefulWidget {
  const AiVoiceAssistantScreen({super.key});

  @override
  State<AiVoiceAssistantScreen> createState() => _AiVoiceAssistantScreenState();
}

class _AiVoiceAssistantScreenState extends State<AiVoiceAssistantScreen> {
  bool _isListening = false;
  String _text = "Tap the microphone and ask something...";
  String _response = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade900,
      appBar: AppBar(
        title: const Text('AI Voice Assistant', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_response.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
                child: Text(_response, style: const TextStyle(color: Colors.white, fontSize: 18), textAlign: TextAlign.center),
              ),
            const SizedBox(height: 50),
            Text(_text, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 30),
            _buildPulseAnimation(),
          ],
        ),
      ),
    );
  }

  Widget _buildPulseAnimation() {
    return InkWell(
      onTap: () {
        setState(() {
          _isListening = !_isListening;
          if (_isListening) {
            _text = "Listening...";
            _response = "";
            // Mock recognition after delay
            Future.delayed(const Duration(seconds: 2), () {
              setState(() {
                _isListening = false;
                _text = '"আজ কত বিক্রি?"';
                _response = 'আজকের মোট বিক্রি ৩৪,৫০০ টাকা।';
              });
            });
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _isListening ? Colors.red : Colors.blue,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (_isListening ? Colors.red : Colors.blue).withValues(alpha: 0.5),
              blurRadius: _isListening ? 30 : 10,
              spreadRadius: _isListening ? 10 : 2,
            ),
          ],
        ),
        child: Icon(_isListening ? Icons.stop : Icons.mic, color: Colors.white, size: 40),
      ),
    );
  }
}
