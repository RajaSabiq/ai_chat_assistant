import 'package:flutter/material.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

/// Demonstrates error handling and recovery scenarios
class ErrorScenariosExample extends StatefulWidget {
  const ErrorScenariosExample({super.key});

  @override
  State<ErrorScenariosExample> createState() => _ErrorScenariosExampleState();
}

class _ErrorScenariosExampleState extends State<ErrorScenariosExample> {
  final List<String> _logs = [];
  bool _isInitialized = false;

  void _log(String message) {
    setState(() {
      _logs.add('${DateTime.now().toIso8601String().substring(11, 19)}: $message');
    });
  }

  void _clearLogs() {
    setState(() {
      _logs.clear();
    });
  }

  Future<void> _demonstrateInvalidApiKey() async {
    _log('Scenario: Invalid API Key');
    _log('Attempting to initialize with empty API key...');
    
    try {
      await AIChatAssistant.initialize(
        apiKey: '',
        initialHistory: [],
      );
      _log('✗ Unexpected: Initialization succeeded');
    } on AssistantInitializationException catch (e) {
      _log('✓ Caught AssistantInitializationException:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateShortApiKey() async {
    _log('Scenario: API Key Too Short');
    _log('Attempting to initialize with short API key...');
    
    try {
      await AIChatAssistant.initialize(
        apiKey: 'short',
        initialHistory: [],
      );
      _log('✗ Unexpected: Initialization succeeded');
    } on AssistantInitializationException catch (e) {
      _log('✓ Caught AssistantInitializationException:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateWhitespaceApiKey() async {
    _log('Scenario: API Key with Whitespace');
    _log('Attempting to initialize with whitespace in API key...');
    
    try {
      await AIChatAssistant.initialize(
        apiKey: '  api-key-with-spaces  ',
        initialHistory: [],
      );
      _log('✗ Unexpected: Initialization succeeded');
    } on AssistantInitializationException catch (e) {
      _log('✓ Caught AssistantInitializationException:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateInvalidMessageHistory() async {
    _log('Scenario: Invalid Message in History');
    _log('Attempting to initialize with empty message text...');
    
    try {
      await AIChatAssistant.initialize(
        apiKey: 'valid-api-key-for-testing-purposes',
        initialHistory: [
          ChatMessage(text: 'Valid message', author: 'user'),
          ChatMessage(text: '', author: 'agent'), // Invalid: empty text
        ],
      );
      _log('✗ Unexpected: Initialization succeeded');
    } on AssistantInitializationException catch (e) {
      _log('✓ Caught AssistantInitializationException:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateEmptyAuthor() async {
    _log('Scenario: Empty Author in Message');
    _log('Attempting to initialize with empty author...');
    
    try {
      await AIChatAssistant.initialize(
        apiKey: 'valid-api-key-for-testing-purposes',
        initialHistory: [
          ChatMessage(text: 'Message text', author: ''), // Invalid: empty author
        ],
      );
      _log('✗ Unexpected: Initialization succeeded');
    } on AssistantInitializationException catch (e) {
      _log('✓ Caught AssistantInitializationException:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateDoubleInitialization() async {
    _log('Scenario: Double Initialization');
    
    try {
      _log('First initialization...');
      await AIChatAssistant.initialize(
        apiKey: 'valid-api-key-for-testing-purposes',
        initialHistory: [],
      );
      _log('✓ First initialization succeeded');
      setState(() {
        _isInitialized = true;
      });
      
      _log('Attempting second initialization without dispose...');
      await AIChatAssistant.initialize(
        apiKey: 'another-api-key',
        initialHistory: [],
      );
      _log('✗ Unexpected: Second initialization succeeded');
    } on StateError catch (e) {
      _log('✓ Caught StateError:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateUninitializedUsage() async {
    _log('Scenario: Using Library Before Initialization');
    
    // Ensure library is not initialized
    AIChatAssistant.dispose();
    setState(() {
      _isInitialized = false;
    });
    
    _log('Attempting to add message without initialization...');
    try {
      await AIChatAssistant.addMessage(
        ChatMessage(text: 'Test', author: 'user'),
      );
      _log('✗ Unexpected: Operation succeeded');
    } on StateError catch (e) {
      _log('✓ Caught StateError:');
      _log('  ${e.message}');
    } catch (e) {
      _log('✗ Unexpected error type: $e');
    }
  }

  Future<void> _demonstrateErrorCallback() async {
    _log('Scenario: Error Callback Invocation');
    _log('Initializing with error callback...');
    
    // Clean up first
    AIChatAssistant.dispose();
    setState(() {
      _isInitialized = false;
    });
    
    try {
      await AIChatAssistant.initialize(
        apiKey: 'valid-api-key-for-testing-purposes',
        initialHistory: [],
        onError: (error) {
          _log('✓ Error callback invoked:');
          _log('  $error');
        },
      );
      
      _log('✓ Initialization with error callback succeeded');
      _log('Note: Error callback will be invoked when AI service fails');
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      _log('✗ Initialization failed: $e');
    }
  }

  Future<void> _demonstrateFallbackSuggestions() async {
    _log('Scenario: Fallback Suggestions');
    _log('Note: When AI service fails after retries,');
    _log('fallback suggestions are provided:');
    _log('  - "I understand"');
    _log('  - "Let me help you with that"');
    _log('  - "Could you provide more details?"');
    _log('');
    _log('This ensures the application remains functional');
    _log('even when the AI service is unavailable.');
  }

  Future<void> _demonstrateRetryLogic() async {
    _log('Scenario: Retry Logic');
    _log('The library implements automatic retry with');
    _log('exponential backoff for network failures:');
    _log('  - Retry 1: after 1 second');
    _log('  - Retry 2: after 2 seconds');
    _log('  - Retry 3: after 4 seconds');
    _log('');
    _log('After 3 failed attempts, fallback suggestions');
    _log('are provided and error callback is invoked.');
  }

  void _cleanupAndReset() {
    _log('Cleaning up...');
    AIChatAssistant.dispose();
    setState(() {
      _isInitialized = false;
    });
    _log('✓ Cleanup complete');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error Scenarios'),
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
          // Scenario buttons
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Error Handling Demonstrations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap scenarios below to see how the library handles errors:',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                
                _buildScenarioCard(
                  'Invalid API Key',
                  'Empty API key validation',
                  Icons.key_off,
                  _demonstrateInvalidApiKey,
                ),
                
                _buildScenarioCard(
                  'Short API Key',
                  'API key length validation',
                  Icons.short_text,
                  _demonstrateShortApiKey,
                ),
                
                _buildScenarioCard(
                  'Whitespace in API Key',
                  'API key format validation',
                  Icons.space_bar,
                  _demonstrateWhitespaceApiKey,
                ),
                
                _buildScenarioCard(
                  'Invalid Message History',
                  'Empty message text validation',
                  Icons.message_outlined,
                  _demonstrateInvalidMessageHistory,
                ),
                
                _buildScenarioCard(
                  'Empty Author',
                  'Message author validation',
                  Icons.person_off,
                  _demonstrateEmptyAuthor,
                ),
                
                _buildScenarioCard(
                  'Double Initialization',
                  'Prevent multiple initialization',
                  Icons.warning,
                  _demonstrateDoubleInitialization,
                ),
                
                _buildScenarioCard(
                  'Uninitialized Usage',
                  'Using library before init',
                  Icons.block,
                  _demonstrateUninitializedUsage,
                ),
                
                _buildScenarioCard(
                  'Error Callback',
                  'Custom error handling',
                  Icons.error_outline,
                  _demonstrateErrorCallback,
                ),
                
                _buildScenarioCard(
                  'Fallback Suggestions',
                  'Default suggestions on failure',
                  Icons.backup,
                  _demonstrateFallbackSuggestions,
                ),
                
                _buildScenarioCard(
                  'Retry Logic',
                  'Exponential backoff strategy',
                  Icons.refresh,
                  _demonstrateRetryLogic,
                ),
                
                const SizedBox(height: 16),
                
                ElevatedButton.icon(
                  onPressed: _isInitialized ? _cleanupAndReset : null,
                  icon: const Icon(Icons.cleaning_services),
                  label: const Text('Cleanup & Reset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[100],
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Log output
          Container(
            height: 200,
            color: Colors.grey[900],
            child: _logs.isEmpty
                ? const Center(
                    child: Text(
                      'Tap scenarios above to see error handling',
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
                            fontSize: 11,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildScenarioCard(
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.play_arrow),
        onTap: onTap,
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
