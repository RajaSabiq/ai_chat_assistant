import 'package:flutter/material.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

void main() {
  runApp(const SimpleTestApp());
}

class SimpleTestApp extends StatelessWidget {
  const SimpleTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple AI Test',
      home: const TestPage(),
    );
  }
}

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  bool _isInitialized = false;
  List<String> _suggestions = [];
  String _status = 'Not initialized';

  @override
  void initState() {
    super.initState();
    _initializeAndTest();
  }

  Future<void> _initializeAndTest() async {
    try {
      setState(() {
        _status = 'Initializing...';
      });

      const apiKey = 'AIzaSyC1NM3WPc8s18ARjiUp5v6zCyunwRYksWI';
      
      final sampleHistory = [
        ChatMessage(
          text: 'Hello! I need help with my recent order.',
          author: 'customer',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        ChatMessage(
          text: 'Hi there! I\'d be happy to help you with your order. Could you please provide your order number?',
          author: 'agent',
          timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
        ),
        ChatMessage(
          text: 'Sure, it\'s ORDER-12345',
          author: 'customer',
          timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
        ),
      ];

      await AIChatAssistant.initialize(
        apiKey: apiKey,
        initialHistory: sampleHistory,
        autoGenerateSuggestions: false, // Disable auto for manual testing
        onError: (error) {
          setState(() {
            _status = 'Error: $error';
          });
        },
      );

      setState(() {
        _isInitialized = true;
        _status = 'Initialized successfully';
      });

    } catch (e) {
      setState(() {
        _status = 'Failed to initialize: $e';
      });
    }
  }

  Future<void> _generateSuggestions() async {
    if (!_isInitialized) return;

    try {
      setState(() {
        _status = 'Generating suggestions...';
      });

      final suggestions = await AIChatAssistant.generateSuggestions();
      
      setState(() {
        _suggestions = suggestions;
        _status = 'Generated ${suggestions.length} suggestions';
      });

    } catch (e) {
      setState(() {
        _status = 'Failed to generate: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple AI Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Status: $_status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            
            ElevatedButton(
              onPressed: _isInitialized ? _generateSuggestions : null,
              child: const Text('Generate Suggestions'),
            ),
            
            const SizedBox(height: 16),
            
            if (_suggestions.isNotEmpty) ...[
              Text(
                'Suggestions:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              
              Expanded(
                child: ListView.builder(
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        title: Text(_suggestions[index]),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Selected: ${_suggestions[index]}'),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ] else ...[
              const Expanded(
                child: Center(
                  child: Text('No suggestions yet. Click the button above.'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    AIChatAssistant.dispose();
    super.dispose();
  }
}