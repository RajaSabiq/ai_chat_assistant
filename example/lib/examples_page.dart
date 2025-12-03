import 'package:flutter/material.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

/// Demonstrates basic usage of the AI Chat Assistant library
class BasicUsageExample extends StatefulWidget {
  const BasicUsageExample({super.key});

  @override
  State<BasicUsageExample> createState() => _BasicUsageExampleState();
}

class _BasicUsageExampleState extends State<BasicUsageExample> {
  final List<String> _logs = [];
  bool _isInitialized = false;

  void _log(String message) {
    setState(() {
      _logs.add('${DateTime.now().toIso8601String().substring(11, 19)}: $message');
    });
  }

  Future<void> _demonstrateInitialization() async {
    _log('Starting initialization...');
    
    try {
      // Example: Initialize with API key and sample history
      await AIChatAssistant.initialize(
        apiKey: 'demo-api-key-for-testing',
        initialHistory: [
          ChatMessage(text: 'Hello!', author: 'customer'),
          ChatMessage(text: 'Hi there!', author: 'agent'),
        ],
        autoGenerateSuggestions: true,
        onError: (error) => _log('Error callback: $error'),
      );
      
      _log('✓ Initialization successful');
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      _log('✗ Initialization failed: $e');
    }
  }

  Future<void> _demonstrateAddMessage() async {
    if (!_isInitialized) {
      _log('✗ Not initialized. Call initialize() first.');
      return;
    }

    _log('Adding a new message...');
    
    try {
      // Example: Add a message to history
      await AIChatAssistant.addMessage(
        ChatMessage(
          text: 'I need help with my order',
          author: 'customer',
        ),
      );
      
      _log('✓ Message added successfully');
      
      // Show current history size
      final history = AIChatAssistant.getHistory();
      _log('  Current history size: ${history.length} messages');
    } catch (e) {
      _log('✗ Failed to add message: $e');
    }
  }

  Future<void> _demonstrateGenerateSuggestions() async {
    if (!_isInitialized) {
      _log('✗ Not initialized. Call initialize() first.');
      return;
    }

    _log('Generating suggestions...');
    
    try {
      // Example: Manually generate suggestions
      final suggestions = await AIChatAssistant.generateSuggestions();
      
      _log('✓ Generated ${suggestions.length} suggestions:');
      for (int i = 0; i < suggestions.length; i++) {
        _log('  ${i + 1}. ${suggestions[i]}');
      }
    } catch (e) {
      _log('✗ Failed to generate suggestions: $e');
    }
  }

  Future<void> _demonstrateGetHistory() async {
    if (!_isInitialized) {
      _log('✗ Not initialized. Call initialize() first.');
      return;
    }

    _log('Retrieving message history...');
    
    try {
      // Example: Get current history
      final history = AIChatAssistant.getHistory();
      
      _log('✓ Retrieved ${history.length} messages:');
      for (final message in history) {
        _log('  [${message.author}]: ${message.text}');
      }
    } catch (e) {
      _log('✗ Failed to get history: $e');
    }
  }

  void _demonstrateDispose() {
    _log('Disposing library...');
    
    // Example: Clean up resources
    AIChatAssistant.dispose();
    
    _log('✓ Library disposed');
    setState(() {
      _isInitialized = false;
    });
  }

  void _clearLogs() {
    setState(() {
      _logs.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Basic Usage Examples'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearLogs,
            tooltip: 'Clear logs',
          ),
        ],
      ),
      body: Column(
        children: [
          // Action buttons
          Container(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _isInitialized ? null : _demonstrateInitialization,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Initialize'),
                ),
                ElevatedButton.icon(
                  onPressed: _isInitialized ? _demonstrateAddMessage : null,
                  icon: const Icon(Icons.add_comment),
                  label: const Text('Add Message'),
                ),
                ElevatedButton.icon(
                  onPressed: _isInitialized ? _demonstrateGenerateSuggestions : null,
                  icon: const Icon(Icons.lightbulb),
                  label: const Text('Generate'),
                ),
                ElevatedButton.icon(
                  onPressed: _isInitialized ? _demonstrateGetHistory : null,
                  icon: const Icon(Icons.history),
                  label: const Text('Get History'),
                ),
                ElevatedButton.icon(
                  onPressed: _isInitialized ? _demonstrateDispose : null,
                  icon: const Icon(Icons.close),
                  label: const Text('Dispose'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[100],
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(),
          
          // Log output
          Expanded(
            child: Container(
              color: Colors.grey[900],
              child: _logs.isEmpty
                  ? const Center(
                      child: Text(
                        'Press buttons above to see API usage examples',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            _logs[index],
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (_isInitialized) {
      AIChatAssistant.dispose();
    }
    super.dispose();
  }
}
