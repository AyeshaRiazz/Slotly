import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../models/chat_message.dart';

class AIHealthChatScreen extends StatefulWidget {
  const AIHealthChatScreen({Key? key}) : super(key: key);

  @override
  State<AIHealthChatScreen> createState() => _AIHealthChatScreenState();
}

class _AIHealthChatScreenState extends State<AIHealthChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final GeminiHealthAssistant _assistant = GeminiHealthAssistant();
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  // Theme colors for light mode only
  final Color _primaryColor = Color(0xFFED7D6D);
  final Color _secondaryColor = Color(0xFF6AB1AB);
  final Color _userBubbleColor = Color(0xFF7FD1C7); // Changed to softer teal
  final Color _aiBubbleColor = Color(0xFFF0F7FF);
  final Color _background = Color(0xFFFAFAFA);
  final Color _textColor = Color(0xFF333333);
  final Color _inputFieldColor = Color(0xFFF4F9FF);

  // Animation controllers
  late AnimationController _typingAnimationController;
  late Animation<double> _typingAnimation;

  @override
  void initState() {
    super.initState();

    _typingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _typingAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _typingAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addWelcomeMessage();
    });
  }

  @override
  void dispose() {
    _typingAnimationController.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    final welcomeMessage = ChatMessage(
      text: "👋 Hello! I'm your AI Health Assistant.\n\nI'm here to provide health guidance and help you understand medical information. Remember, I offer general information only - always consult healthcare professionals for medical advice.\n\nHow can I assist you today?",
      isUser: false,
      timestamp: DateTime.now(),
    );

    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _messages.add(welcomeMessage);
        });
        _scrollToBottom();
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty || _isLoading) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    final userMsg = ChatMessage(
      text: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final response = await _assistant.getHealthResponse(userMessage);

      // Clean the response further to ensure no cut-offs
      String cleanedResponse = _ensureCompleteResponse(response);

      // Add appropriate emoji
      String formattedResponse = _addEmoji(cleanedResponse);

      final aiMessage = ChatMessage(
        text: formattedResponse,
        isUser: false,
        timestamp: DateTime.now(),
      );

      await Future.delayed(Duration(milliseconds: 800));

      if (mounted) {
        setState(() {
          _messages.add(aiMessage);
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      print('Error: $e');
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            text: "⚠️ I'm experiencing technical difficulties. Please check your internet connection or try again later.",
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isLoading = false;
        });
        _scrollToBottom();
      }
    }
  }

  String _ensureCompleteResponse(String response) {
    // Remove common cut-off patterns
    response = response.trim();

    // Remove trailing incomplete words/phrases
    List<String> cutOffPatterns = [
      'try a', 'try an', 'try the', 'for', 'with', 'and', 'or', 'but',
      'such as', 'like', 'including', 'especially'
    ];

    for (String pattern in cutOffPatterns) {
      String lowerPattern = pattern.toLowerCase();
      String lowerResponse = response.toLowerCase();
      if (lowerResponse.endsWith(lowerPattern)) {
        response = response.substring(0, response.length - pattern.length).trim();
      }
    }

    // Ensure ends with punctuation
    if (!response.endsWith('.') && !response.endsWith('!') && !response.endsWith('?')) {
      response += '.';
    }

    return response;
  }

  String _addEmoji(String response) {
    response = response.replaceAll('🌸', '').replaceAll('💖', '').replaceAll('✨', '');

    String lowerResponse = response.toLowerCase();

    if (lowerResponse.contains('emergency') || lowerResponse.contains('urgent')) {
      return "⚠️ $response";
    } else if (lowerResponse.contains('advice') || lowerResponse.contains('suggestion')) {
      return "💡 $response";
    } else if (lowerResponse.contains('exercise') || lowerResponse.contains('fitness')) {
      return "🏃‍♂️ $response";
    } else if (lowerResponse.contains('diet') || lowerResponse.contains('nutrition') ||
        lowerResponse.contains('meal') || lowerResponse.contains('food')) {
      return "🥗 $response";
    } else if (lowerResponse.contains('sleep') || lowerResponse.contains('rest')) {
      return "😴 $response";
    } else if (lowerResponse.contains('pain') || lowerResponse.contains('headache') ||
        lowerResponse.contains('hurt')) {
      return "🤕 $response";
    } else {
      return "👨‍⚕️ $response";
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_secondaryColor, Color(0xFF4A9E97)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _secondaryColor.withOpacity(0.15),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(
                Icons.health_and_safety,
                color: Colors.white,
                size: 18,
              ),
            ),
            SizedBox(width: 8),
          ],

          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isUser ? _userBubbleColor : _aiBubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                    bottomLeft: isUser ? Radius.circular(18) : Radius.circular(4),
                    bottomRight: isUser ? Radius.circular(4) : Radius.circular(18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                  gradient: isUser
                      ? LinearGradient(
                    colors: [_userBubbleColor, Color(0xFF63C2B6)], // Softer gradient
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isUser) ...[
                            Row(
                              children: [
                                Text(
                                  'Health Assistant',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _secondaryColor,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.verified,
                                  size: 12,
                                  color: _secondaryColor,
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                          ],
                          Text(
                            message.text,
                            style: TextStyle(
                              fontSize: 15,
                              color: isUser ? Colors.white : _textColor,
                              height: 1.4,
                              fontWeight: isUser ? FontWeight.w500 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _formatTime(message.timestamp),
                            style: TextStyle(
                              fontSize: 10,
                              color: isUser ? Colors.white.withOpacity(0.8) : Colors.grey[600], // Brighter timestamp for user
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isUser) ...[
            SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_userBubbleColor, Color(0xFF63C2B6)], // Use same color as bubble
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _userBubbleColor.withOpacity(0.15),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_secondaryColor, Color(0xFF4A9E97)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _secondaryColor.withOpacity(0.15),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Icon(
              Icons.health_and_safety,
              color: Colors.white,
              size: 18,
            ),
          ),
          SizedBox(width: 12),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _aiBubbleColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < 3; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2),
                    child: ScaleTransition(
                      scale: _typingAnimation,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _secondaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickQuestions() {
    final quickQuestions = [
      "What helps with headaches?",
      "Tips for better sleep?",
      "Healthy meal ideas?",
      "How to boost immunity?",
      "Which doctor for stomach pain?",
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 16, bottom: 12),
            child: Text(
              'Quick Questions',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textColor.withOpacity(0.7),
                letterSpacing: 0.3,
              ),
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: quickQuestions.map((question) {
              return GestureDetector(
                onTap: () {
                  _messageController.text = question;
                  _sendMessage();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _secondaryColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _secondaryColor.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    question,
                    style: TextStyle(
                      fontSize: 13,
                      color: _secondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.withOpacity(0.08),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _inputFieldColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: Color(0xFFE1F0FF),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.03),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              constraints: BoxConstraints(
                minHeight: 48,
                maxHeight: 120,
              ),
              child: SingleChildScrollView(
                reverse: true,
                child: TextField(
                  controller: _messageController,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type your health question here...',
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, Color(0xFFD2695A)], // Keep send button pink
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.2),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: _sendMessage,
              icon: Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.08),
                    width: 1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_rounded, size: 24),
                    color: _textColor,
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                  SizedBox(width: 8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_secondaryColor, Color(0xFF4A9E97)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _secondaryColor.withOpacity(0.15),
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.health_and_safety,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Health Assistant',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _textColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'AI Medical Guidance',
                          style: TextStyle(
                            fontSize: 12,
                            color: _textColor.withOpacity(0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _secondaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _secondaryColor.withOpacity(0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.bolt,
                          size: 12,
                          color: _secondaryColor,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Gemini AI',
                          style: TextStyle(
                            fontSize: 11,
                            color: _secondaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Color(0xFFFFF9F0),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFFFD9B3).withOpacity(0.5),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Color(0xFFFF9800),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'For informational purposes only. Consult healthcare professionals for medical advice.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFFF9800),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
            if (_messages.length <= 1) _buildQuickQuestions(),
            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.only(bottom: 16),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < _messages.length) {
                        return _buildMessageBubble(_messages[index]);
                      } else {
                        return _buildTypingIndicator();
                      }
                    },
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _background.withOpacity(0.8),
                            _background.withOpacity(0)
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildInputField(),
          ],
        ),
      ),
    );
  }
}