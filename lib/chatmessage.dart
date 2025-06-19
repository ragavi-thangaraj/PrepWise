class ChatMessage {
  final int? id;
  final String message;
  final String sender;
  final DateTime timestamp;

  ChatMessage({this.id, required this.message, required this.sender, required this.timestamp});

  Map<String, dynamic> toMap() => {
    'id': id,
    'message': message,
    'sender': sender,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: map['id'],
    message: map['message'],
    sender: map['sender'],
    timestamp: DateTime.parse(map['timestamp']),
  );
}