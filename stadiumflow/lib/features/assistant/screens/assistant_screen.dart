import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/gemini_service.dart';
import '../../../core/providers/context_provider.dart';
import '../../../shared/models/assistant_models.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    // Add a welcome message from the assistant
    _messages.add(ChatMessage(
      text: 'Hi there! 👋 I\'m your StadiumFlow Assistant. '
          'Ask me about food, restrooms, wait times, or directions — '
          'I\'m here to help!',
      sender: MessageSender.assistant,
      timestamp: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stadium Assistant'),
        actions: [
          Semantics(
            label: 'Voice input button',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.mic),
              onPressed: _handleVoiceInput,
              tooltip: 'Voice input',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Proactive suggestions banner
          _buildSuggestionsBanner(),

          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessage(_messages[index]);
              },
            ),
          ),

          // Input field
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildSuggestionsBanner() {
    // TODO: Implement proactive suggestions (fetched periodically)
    return const SizedBox.shrink();
  }

  Widget _buildMessage(ChatMessage message) {
    final isUser = message.sender == MessageSender.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).primaryColor
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
              ),
            ),
            if (message.actions != null) ...[
              const SizedBox(height: 8),
              ...message.actions!.map(_buildActionButton),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(MessageAction action) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        label: '${action.label} button',
        button: true,
        child: OutlinedButton(
          onPressed: () => _handleAction(action),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Theme.of(context).primaryColor),
            minimumSize: const Size(double.infinity, 40),
          ),
          child: Text(action.label),
        ),
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: 'Message input field',
              textField: true,
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Ask me anything...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: 'Send message button',
            button: true,
            child: IconButton(
              icon: _isSending
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              onPressed: _isSending ? null : _sendMessage,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isSending) return;

    // Add user message
    setState(() {
      _isSending = true;
      _messages.add(ChatMessage(
        text: message,
        sender: MessageSender.user,
        timestamp: DateTime.now(),
      ));
    });
    _messageController.clear();
    _scrollToBottom();

    // Get context
    final userContext = await ref.read(userContextProvider.future);

    // Send to Gemini
    final response = await ref.read(geminiServiceProvider).sendMessage(
      message: message,
      context: userContext,
    );

    // Add assistant response
    setState(() {
      _isSending = false;
      _messages.add(ChatMessage(
        text: response.text,
        sender: MessageSender.assistant,
        timestamp: DateTime.now(),
        actions: _getActionsForResponse(response),
      ));
    });
    _scrollToBottom();
  }

  List<MessageAction>? _getActionsForResponse(AssistantResponse response) {
    if (response.intent == AssistantIntent.navigate &&
        response.destinationId != null) {
      return [
        MessageAction(
          label: 'Navigate →',
          type: ActionType.navigate,
          data: response.destinationId,
        ),
      ];
    }
    return null;
  }

  void _handleAction(MessageAction action) {
    switch (action.type) {
      case ActionType.navigate:
        // TODO: Navigate to facility (Day 3-4)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Navigation to ${action.data} coming soon!')),
        );
        break;
      case ActionType.queue:
        // TODO: Join queue
        break;
      case ActionType.info:
        break;
    }
  }

  void _handleVoiceInput() {
    // TODO: Implement voice input
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice input coming soon!')),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
