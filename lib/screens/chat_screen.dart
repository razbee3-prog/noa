import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/message.dart';
import '../services/chat_service.dart';
import '../theme/noa_theme.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import 'settings_screen.dart';

const _uuid = Uuid();

class ChatScreen extends StatefulWidget {
  final VoidCallback? onSignOut;
  const ChatScreen({super.key, this.onSignOut});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];

  String _chatId = '';
  String _sessionId = '';
  String _chatTitle = 'New Chat';
  bool _isStreaming = false;
  bool _titleGenerated = false;
  bool _cancelled = false;

  // Chat history
  List<Map<String, dynamic>> _chatHistory = [];
  bool _showHistory = false;

  // Suggestion chips
  static const List<String> _allChips = [
    'Break down my paycheck',
    'How can I save more?',
    'Explain my benefits',
    'Am I on track for retirement?',
    'Help me budget this month',
    'What is an HSA?',
    'Review my spending',
    'Career growth tips',
    'How do I invest?',
    'Explain my 401k options',
    'Help me reduce debt',
  ];
  List<String> _currentChips = [];

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  Future<void> _initSession() async {
    final prefs = await SharedPreferences.getInstance();
    _sessionId = prefs.getString('session_id') ?? '';
    final valid = RegExp(r'^sid-\d+-[a-z0-9]+$').hasMatch(_sessionId);
    if (_sessionId.isEmpty || !valid) {
      _sessionId = _chatService.generateSessionId();
      await prefs.setString('session_id', _sessionId);
    }
    _startNewChat();
    _loadChatHistory();
    _rotateChips();
  }

  void _startNewChat() {
    setState(() {
      _chatId = _chatService.generateChatId();
      _messages.clear();
      _chatTitle = 'New Chat';
      _isStreaming = false;
      _titleGenerated = false;
      _showHistory = false;
    });
    _rotateChips();
  }

  void _rotateChips() {
    final shuffled = List<String>.from(_allChips)..shuffle();
    setState(() {
      _currentChips = shuffled.take(4).toList();
    });
  }

  Future<void> _loadChatHistory() async {
    final chats = await _chatService.loadChats(_sessionId);
    setState(() {
      _chatHistory = chats;
    });
  }

  Future<void> _loadChat(Map<String, dynamic> chat) async {
    final messages = List<Map<String, dynamic>>.from(chat['messages'] ?? []);
    setState(() {
      _chatId = chat['id'];
      _chatTitle = chat['title'] ?? 'Chat';
      _titleGenerated = true;
      _showHistory = false;
      _messages.clear();
      for (final msg in messages) {
        _messages.add(Message(
          id: _uuid.v4(),
          text: msg['content'] ?? '',
          isUser: msg['role'] == 'user',
        ));
      }
    });
  }

  List<Map<String, String>> _buildHistory() {
    return _messages
        .where((m) => !m.isStreaming)
        .map((m) => {
              'role': m.isUser ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _stopStreaming() {
    setState(() {
      _cancelled = true;
    });
  }

  Future<void> _sendMessage(String text) async {
    if (_isStreaming) return;

    final userMessage = Message(
      id: _uuid.v4(),
      text: text,
      isUser: true,
    );

    final noaMessage = Message(
      id: _uuid.v4(),
      text: '',
      isUser: false,
      isStreaming: true,
    );

    setState(() {
      _messages.add(userMessage);
      _messages.add(noaMessage);
      _isStreaming = true;
      _cancelled = false;
    });
    _scrollToBottom();

    String accumulated = '';

    try {
      final apiMessages = _messages
          .where((m) => !m.isStreaming && m.text.isNotEmpty)
          .map((m) => <String, String>{
            'role': m.isUser ? 'user' : 'assistant',
            'content': m.text,
          })
          .toList();

      final stream = _chatService.sendMessage(
        chatId: _chatId,
        sessionId: _sessionId,
        messages: apiMessages,
      );

      await for (final event in stream) {
        if (_cancelled) break;
        if (event.data == '[DONE]') break;

        try {
          final data = jsonDecode(event.data);
          if (data['text'] != null) {
            accumulated += data['text'];
            setState(() {
              final idx = _messages.length - 1;
              _messages[idx] = _messages[idx].copyWith(text: accumulated);
            });
            _scrollToBottom();
          }
        } catch (_) {}
      }
    } catch (e) {
      if (accumulated.isEmpty && !_cancelled) {
        if (e is SocketException || e.toString().contains('SocketException')) {
          accumulated =
              'It looks like you\'re offline. Please check your connection and try again.';
        } else if (e.toString().contains('TimeoutException')) {
          accumulated = 'The request timed out. Please try again.';
        } else if (e.toString().contains('429') || e.toString().contains('rate_limit')) {
          accumulated =
              'You\'re sending messages too quickly. Please wait a moment and try again.';
        } else {
          accumulated = 'Something went wrong. Please try again.';
        }
      }
    }

    if (_cancelled && accumulated.isEmpty) {
      setState(() {
        _messages.removeLast();
        _isStreaming = false;
        _cancelled = false;
      });
      return;
    }

    setState(() {
      final idx = _messages.length - 1;
      _messages[idx] = _messages[idx].copyWith(
        text: accumulated,
        isStreaming: false,
      );
      _isStreaming = false;
      _cancelled = false;
    });
    _scrollToBottom();

    if (!_titleGenerated && _messages.length >= 2 && accumulated.isNotEmpty) {
      _titleGenerated = true;
      final title = await _chatService.generateTitle(
        userMessage: text,
        noaResponse: accumulated,
      );
      setState(() => _chatTitle = title);
    }

    if (accumulated.isNotEmpty) {
      _chatService.saveChat(
        chatId: _chatId,
        sessionId: _sessionId,
        title: _chatTitle,
        messages: _buildHistory(),
      );
      _loadChatHistory();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chatService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Open chat history',
          onPressed: () => setState(() => _showHistory = !_showHistory),
        ),
        title: Text(
          _chatTitle,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: NoaColors.primary),
            tooltip: 'Start new chat',
            onPressed: _startNewChat,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: NoaColors.textSecondary, size: 22),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    sessionId: _sessionId,
                    onDataCleared: () {
                      _initSession();
                    },
                    onSignOut: widget.onSignOut,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: _messages.isEmpty ? _buildWelcome() : _buildMessages(),
                ),
                ChatInput(
                  onSend: _sendMessage,
                  onStop: _stopStreaming,
                  isStreaming: _isStreaming,
                ),
              ],
            ),
            if (_showHistory) _buildHistoryDrawer(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: NoaSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Noa avatar with subtle shadow
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: NoaColors.primary,
                borderRadius: NoaRadius.fullAll,
                boxShadow: [
                  BoxShadow(
                    color: NoaColors.primary.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'N',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(height: NoaSpacing.lg),
            Text(
              'Hey, I\'m Noa',
              style: NoaTypography.heading,
            ),
            const SizedBox(height: NoaSpacing.sm),
            Text(
              'Your AI financial wellness assistant.\nHow can I help you today?',
              textAlign: TextAlign.center,
              style: NoaTypography.body.copyWith(
                color: NoaColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: NoaSpacing.xl),
            Wrap(
              spacing: NoaSpacing.sm,
              runSpacing: NoaSpacing.sm,
              alignment: WrapAlignment.center,
              children: _currentChips.map((chip) {
                return _ChipButton(
                  label: chip,
                  onTap: () => _sendMessage(chip),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: NoaSpacing.md),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        return MessageBubble(
          key: ValueKey(message.id),
          message: message,
          onThumbsUp: () => _chatService.sendFeedback(
            chatId: _chatId,
            messageId: message.id,
            type: 'up',
          ),
          onThumbsDown: () => _chatService.sendFeedback(
            chatId: _chatId,
            messageId: message.id,
            type: 'down',
          ),
        );
      },
    );
  }

  Widget _buildHistoryDrawer() {
    return GestureDetector(
      onTap: () => setState(() => _showHistory = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: Colors.black26,
        child: Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width * 0.75,
              decoration: const BoxDecoration(
                color: NoaColors.background,
                boxShadow: NoaShadows.elevated,
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(NoaSpacing.md),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Chats', style: NoaTypography.title),
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: NoaColors.primary,
                            ),
                            tooltip: 'Start new chat',
                            onPressed: _startNewChat,
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: _chatHistory.isEmpty
                          ? Center(
                              child: Text(
                                'No previous chats',
                                style: NoaTypography.caption.copyWith(
                                  color: NoaColors.textTertiary,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _chatHistory.length,
                              itemBuilder: (context, index) {
                                final chat = _chatHistory[index];
                                final isActive = chat['id'] == _chatId;
                                return ListTile(
                                  title: Text(
                                    chat['title'] ?? 'Chat',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isActive
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isActive
                                          ? NoaColors.primary
                                          : NoaColors.textPrimary,
                                    ),
                                  ),
                                  tileColor: isActive
                                      ? NoaColors.primarySurface
                                      : null,
                                  onTap: () => _loadChat(chat),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Suggestion chip with scale-on-press + ink splash
class _ChipButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _ChipButton({required this.label, required this.onTap});

  @override
  State<_ChipButton> createState() => _ChipButtonState();
}

class _ChipButtonState extends State<_ChipButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onTap();
        },
        onTapCancel: () => _controller.reverse(),
        child: ScaleTransition(
          scale: _scale,
          child: Material(
            color: NoaColors.surface,
            borderRadius: NoaRadius.fullAll,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: NoaRadius.fullAll,
              splashColor: NoaColors.primary.withValues(alpha: 0.08),
              highlightColor: NoaColors.primary.withValues(alpha: 0.04),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: NoaSpacing.md,
                  vertical: NoaSpacing.md * 0.75,
                ),
                decoration: BoxDecoration(
                  borderRadius: NoaRadius.fullAll,
                  border: Border.all(color: NoaColors.border),
                ),
                child: Text(
                  widget.label,
                  style: NoaTypography.caption.copyWith(
                    color: NoaColors.textBody,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
