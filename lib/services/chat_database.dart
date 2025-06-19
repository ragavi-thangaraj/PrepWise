import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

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

class ChatDatabase {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'chat_history.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE chat_messages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            message TEXT,
            sender TEXT,
            timestamp TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<void> insertMessage(ChatMessage msg) async {
    final db = await database;
    await db.insert('chat_messages', msg.toMap());
  }

  static Future<List<ChatMessage>> getMessagesFromLastNDays(int days) async {
    final db = await database;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final maps = await db.query(
      'chat_messages',
      where: 'timestamp >= ?',
      whereArgs: [cutoff.toIso8601String()],
      orderBy: 'timestamp ASC',
    );
    return maps.map((m) => ChatMessage.fromMap(m)).toList();
  }

  static Future<void> deleteOldMessages(int days) async {
    final db = await database;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    await db.delete(
      'chat_messages',
      where: 'timestamp < ?',
      whereArgs: [cutoff.toIso8601String()],
    );
  }

  static Future<void> deleteAllMessages() async {
    final db = await database;
    await db.delete('chat_messages');
  }
}
