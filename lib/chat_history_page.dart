import 'dart:math';
import 'package:flutter/material.dart';
import 'services/chat_database.dart';

class ChatHistoryPage extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  ChatHistoryPage({required this.themeMode, required this.onToggleTheme, Key? key}) : super(key: key);
  @override
  _ChatHistoryPageState createState() => _ChatHistoryPageState();
}

class _ChatHistoryPageState extends State<ChatHistoryPage> {
  List<ChatMessage> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final messages = await ChatDatabase.getMessagesFromLastNDays(10);
    setState(() {
      _history = messages;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeMode == ThemeMode.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat History'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Stack(
        children: [
          if (isDark) _FloatingDarkIconsBackground(),
          _loading
              ? Center(child: CircularProgressIndicator())
              : _history.isEmpty
                  ? Center(child: Text('No chat history in the last 10 days.', style: TextStyle(color: isDark ? Colors.white : null)))
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, idx) {
                        final msg = _history[idx];
                        return Container(
                          color: isDark
                              ? (msg.sender == 'user' ? Colors.purple[700] : Colors.grey[800])
                              : null,
                          child: ListTile(
                            title: Text(msg.message, style: TextStyle(color: isDark ? Colors.white : null)),
                            subtitle: Text(
                              '${msg.sender} • ${msg.timestamp.toLocal()}',
                              style: TextStyle(color: isDark ? Colors.grey[300] : null, fontSize: 12),
                            ),
                          ),
                        );
                      },
                    ),
        ],
      ),
      backgroundColor: isDark ? Colors.black : null,
    );
  }
}

class _FloatingDarkIconsBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _FloatingIconsPainter(),
        ),
      ),
    );
  }
}

class _FloatingIconsPainter extends CustomPainter {
  final Random _random = Random();
  @override
  void paint(Canvas canvas, Size size) {
    final icon = Icons.bubble_chart;
    final paint = Paint()..color = Colors.grey[900]!.withOpacity(0.2);
    for (int i = 0; i < 8; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;
      final iconSize = 48.0 + _random.nextDouble() * 32.0;
      final builder = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: iconSize,
            fontFamily: icon.fontFamily,
            color: paint.color,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      builder.layout();
      builder.paint(canvas, Offset(x, y));
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
