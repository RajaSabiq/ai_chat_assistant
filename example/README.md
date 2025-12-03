# AI Chat Assistant Example App

This example application demonstrates all features of the AI Chat Assistant library.

## Setup

1. **Get a Gemini API Key**
   - Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Create a new API key
   - Copy the key

2. **Configure the API Key**
   - Copy `.env.example` to `.env`
   - Replace `your_api_key_here` with your actual API key:
     ```
     GEMINI_API_KEY=your_actual_api_key_here
     ```

3. **Install Dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the App**
   ```bash
   flutter run
   ```

## Features Demonstrated

### Main Chat Screen
The home screen shows a complete chat interface with:
- Sample conversation history
- AI-powered suggestion generation
- Text input with send functionality
- Real-time message display

### Basic Usage Examples
Access via the menu (⋮) → "Basic Usage"

Demonstrates:
- Library initialization with API key
- Adding messages to history
- Generating suggestions manually
- Retrieving message history
- Proper disposal of resources

Interactive console shows each API call and its result.

### Customization Examples
Access via the menu (⋮) → "Customization"

Shows three customization approaches:
1. **Default Styling** - Material Design defaults
2. **Custom Styling** - Colors, fonts, padding, borders
3. **Custom Builders** - Complete widget customization

### Error Scenarios
Access via the menu (⋮) → "Error Scenarios"

Demonstrates error handling for:
- Invalid API keys (empty, too short, whitespace)
- Invalid message data (empty text, empty author)
- Double initialization attempts
- Using library before initialization
- Error callbacks and fallback suggestions
- Retry logic with exponential backoff

## Code Examples

### Basic Initialization
```dart
await AIChatAssistant.initialize(
  apiKey: 'your-gemini-api-key',
  initialHistory: [
    ChatMessage(text: 'Hello', author: 'customer'),
    ChatMessage(text: 'Hi there!', author: 'agent'),
  ],
  autoGenerateSuggestions: true,
);
```

### Using the Widgets
```dart
// Display AI suggestions
AISuggestionWidget(
  onSuggestionTap: (suggestion) {
    print('Selected: $suggestion');
  },
)

// Text input with AI integration
AITextInputWidget(
  onSend: (text) async {
    await AIChatAssistant.addMessage(
      ChatMessage(text: text, author: 'agent'),
    );
  },
)
```

### Custom Styling
```dart
AISuggestionWidget(
  onSuggestionTap: (suggestion) { },
  style: SuggestionStyle(
    backgroundColor: Colors.blue,
    textColor: Colors.white,
    borderRadius: BorderRadius.circular(20),
    padding: EdgeInsets.all(12),
  ),
)
```

## Platform Support

- **iOS**: Uses Gemini API (cloud)
- **Android 14+**: Uses Gemini Nano (on-device) with API fallback
- **Android <14**: Uses Gemini API (cloud)

The library automatically detects the platform and selects the optimal AI service.

## Troubleshooting

### "Please set GEMINI_API_KEY in .env file"
- Make sure you've created a `.env` file (not just `.env.example`)
- Verify your API key is correctly set in the `.env` file
- Restart the app after updating the `.env` file

### "Initialization Error"
- Check that your API key is valid
- Ensure you have internet connectivity (for Gemini API)
- Review the error message for specific details

### Suggestions not generating
- Verify the library is initialized
- Check the error callback for detailed error messages
- Ensure your API key has proper permissions

## Learn More

- [Library Documentation](../README.md)
- [API Reference](../lib/ai_chat_assistant.dart)
- [Google AI Studio](https://makersuite.google.com/)
