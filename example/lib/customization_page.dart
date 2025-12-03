import 'package:flutter/material.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

/// Demonstrates customization options for the AI Chat Assistant widgets
class CustomizationExample extends StatefulWidget {
  const CustomizationExample({super.key});

  @override
  State<CustomizationExample> createState() => _CustomizationExampleState();
}

class _CustomizationExampleState extends State<CustomizationExample> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customization Examples'),
      ),
      body: Column(
        children: [
          // Tab selector
          Container(
            color: Colors.grey[200],
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton('Default', 0),
                ),
                Expanded(
                  child: _buildTabButton('Custom Style', 1),
                ),
                Expanded(
                  child: _buildTabButton('Custom Builder', 2),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: _buildTabContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.blue : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.blue : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildDefaultExample();
      case 1:
        return _buildCustomStyleExample();
      case 2:
        return _buildCustomBuilderExample();
      default:
        return const SizedBox();
    }
  }

  Widget _buildDefaultExample() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Default Styling',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Using Material Design defaults that adapt to app theme:',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          // Default suggestion widget
          const Text('AISuggestionWidget (default):'),
          const SizedBox(height: 8),
          Container(
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: AISuggestionWidget(
              onSuggestionTap: (suggestion) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selected: $suggestion')),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Default text input widget
          const Text('AITextInputWidget (default):'),
          const SizedBox(height: 8),
          AITextInputWidget(
            onSend: (text) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Sent: $text')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCustomStyleExample() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Custom Styling',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Customized colors, fonts, padding, and borders:',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          // Custom styled suggestion widget
          const Text('AISuggestionWidget (custom style):'),
          const SizedBox(height: 8),
          Container(
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: AISuggestionWidget(
              onSuggestionTap: (suggestion) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selected: $suggestion')),
                );
              },
              style: const SuggestionStyle(
                backgroundColor: Color(0xFF1E88E5),
                textColor: Colors.white,
                textStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                borderRadius: BorderRadius.all(Radius.circular(20)),
                elevation: 4,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Custom styled text input widget
          const Text('AITextInputWidget (custom style):'),
          const SizedBox(height: 8),
          AITextInputWidget(
            onSend: (text) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Sent: $text')),
              );
            },
            decoration: InputDecoration(
              hintText: 'Type something amazing...',
              filled: true,
              fillColor: Colors.purple[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Colors.purple, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.purple[200]!, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Colors.purple, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              color: Colors.purple,
            ),
            sendButton: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomBuilderExample() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Custom Builder',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete widget customization through builder functions:',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          // Custom builder suggestion widget
          const Text('AISuggestionWidget (custom builder):'),
          const SizedBox(height: 8),
          Container(
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: AISuggestionWidget(
              onSuggestionTap: (suggestion) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selected: $suggestion')),
                );
              },
              suggestionBuilder: (context, suggestion) {
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange[300]!, Colors.orange[500]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            suggestion,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Custom loading widget
          const Text('Custom loading and error widgets:'),
          const SizedBox(height: 8),
          Container(
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
              loadingWidget: Container(
                padding: const EdgeInsets.all(16),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'AI is thinking...',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              errorWidget: Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    const Text('Oops! Something went wrong'),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
