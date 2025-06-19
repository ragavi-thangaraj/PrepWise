import 'package:flutter/material.dart';
import 'profile_page.dart';
import 'services/mistral_api_service.dart';
import 'services/chat_database.dart';
import 'chat_history_page.dart';

class ChatBotPage extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? themeMode;
  ChatBotPage({this.onToggleTheme, this.themeMode});
  @override
  _ChatBotPageState createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final MistralApiService _apiService = MistralApiService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Do not load chat history into the chat UI on app start
    ChatDatabase.deleteOldMessages(10); // Clean up old messages on start
  }

  void _sendMessage() async {
    final userInput = _controller.text.trim();
    if (userInput.isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'text': userInput});
      _isLoading = true;
      _controller.clear();
    });
    await ChatDatabase.insertMessage(ChatMessage(
      message: userInput,
      sender: 'user',
      timestamp: DateTime.now(),
    ));
    final response = await _apiService.sendMessage(userInput);
    setState(() {
      _messages.add({'role': 'bot', 'text': response ?? 'No response'});
      _isLoading = false;
    });
    await ChatDatabase.insertMessage(ChatMessage(
      message: response ?? 'No response',
      sender: 'bot',
      timestamp: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = (widget.themeMode ?? Theme.of(context).brightness == Brightness.dark) == ThemeMode.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.deepPurple.shade50,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: Colors.deepPurple),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(Icons.person),
                    title: Text('Profile'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage()));
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.history),
                    title: Text('Chat History'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatHistoryPage(
                            themeMode: widget.themeMode!,
                            onToggleTheme: widget.onToggleTheme!,
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.delete),
                    title: Text('Delete Chat History'),
                    onTap: () async {
                      Navigator.pop(ctx);
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Delete All Chat History?'),
                          content: Text('This will permanently delete all chat messages from your device.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ChatDatabase.deleteAllMessages();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('All chat history deleted.')),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.deepPurple),
            onPressed: widget.onToggleTheme,
          ),
        ],
        title: Text('PrepWise'),
      ),
      body: Stack(
        children: [
          if (isDark) ...[
            // More floating dark grey icons in the background
            Positioned(top: 80, left: 30, child: Opacity(opacity: 0.15, child: Icon(Icons.bubble_chart, size: 100, color: Colors.grey[800]))),
            Positioned(bottom: 120, right: 40, child: Opacity(opacity: 0.12, child: Icon(Icons.auto_awesome, size: 80, color: Colors.grey[900]))),
            Positioned(bottom: 40, left: 80, child: Opacity(opacity: 0.10, child: Icon(Icons.star, size: 60, color: Colors.grey[700]))),
            Positioned(top: 200, right: 60, child: Opacity(opacity: 0.13, child: Icon(Icons.cloud, size: 90, color: Colors.grey[850]))),
            Positioned(bottom: 200, left: 20, child: Opacity(opacity: 0.11, child: Icon(Icons.circle, size: 70, color: Colors.grey[900]))),
            Positioned(top: 300, left: 200, child: Opacity(opacity: 0.09, child: Icon(Icons.hexagon, size: 80, color: Colors.grey[800]))),
            Positioned(bottom: 300, right: 100, child: Opacity(opacity: 0.14, child: Icon(Icons.star_border, size: 65, color: Colors.grey[850]))),
            Positioned(top: 400, right: 10, child: Opacity(opacity: 0.10, child: Icon(Icons.brightness_2, size: 75, color: Colors.grey[900]))),
          ],
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _messages.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_isLoading && index == _messages.length) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final msg = _messages[index];
                    final isUser = msg['role'] == 'user';
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.symmetric(vertical: 4),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? (isUser ? Colors.deepPurple : Colors.grey[800])
                              : (isUser ? Colors.deepPurple.shade100 : Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg['text'] ?? '',
                          style: TextStyle(
                            color: isDark
                                ? (isUser ? Colors.white : Colors.white70)
                                : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: isDark ? Colors.deepPurple : Colors.deepPurple,
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: isDark ? Colors.deepPurple : Colors.deepPurple,
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: isDark ? Colors.deepPurpleAccent : Colors.deepPurple,
                              width: 2.5,
                            ),
                          ),
                          filled: true,
                          fillColor: isDark ? Colors.black : null,
                        ),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        cursorColor: isDark ? Colors.deepPurpleAccent : Colors.deepPurple,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: Colors.deepPurple),
                      onPressed: _isLoading ? null : _sendMessage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
