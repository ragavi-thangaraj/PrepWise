import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:developer';

class MistralApiService {
  static const String _apiUrl = 'https://api.mistral.ai/v1/chat/completions';
  static const String _accessToken = '7cPbyeLvLDTf7IS1eITUqcC5mDLxlzH2';
  static const String _model = 'mistral-large-latest';
  //static const String _systemPrompt = "You are a helpful, practical, and emotionally supportive job and coding assistant. Always keep your answers short, actionable, and encouraging. If the user asks for a coding problem with a specific intensity (like 'hard', 'medium', or 'easy'), analyze the request and provide a relevant problem or advice. Always show empathy and support in your tone.";

  String _stripMarkdown(String text) {
    return text
        .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'$1')
        .replaceAll(RegExp(r'`{3,}([\s\S]*?)`{3,}'), r'\n\n$1\n\n')
        .replaceAll(RegExp(r'`([^`]+)`'), r'$1')
        .replaceAll(RegExp(r'\*([^*]+)\*'), r'$1')
        .replaceAll(RegExp(r'_([^_]+)_'), r'$1')
        .replaceAll(RegExp(r'\$1'), ' ')
        .replaceAll(RegExp(r'\u0001|\u0002'), '')
        .replaceAll(RegExp(r'^\s+|\s+\n'), '')
        .trim();
  }

  String _limitPoints(String text) {
    // Find all points and keep only the first 5
    final lines = text.split('\n');
    List<String> result = [];
    int pointCount = 0;
    for (final line in lines) {
      if (RegExp(r'^(\d+\.|[-•]) ').hasMatch(line.trim())) {
        pointCount++;
        if (pointCount > 5) continue;
        // Remove leading numbers/hyphens and add a space before the point
        result.add(' ' + line.replaceFirst(RegExp(r'^(\d+\.|[-•])\s*'), ''));
      } else {
        result.add(line);
      }
    }
    return result.join('\n');
  }

  String _formatSections(String text, {bool isMotivational = false}) {
    String formatted = (text)
      .replaceAll(RegExp(r'Problem statement\s*:'), '\n\nProblem statement:')
      .replaceAll(RegExp(r'Sample Input\s*:'), '\n\nSample Input:')
      .replaceAll(RegExp(r'Sample Output\s*:'), '\n\nSample Output:')
      .replaceAll(RegExp(r'Constraints\s*:'), '\n\nConstraints:')
      .replaceAll(RegExp(r'Topic tags\s*:'), '\n\nTopic tags:')
      .replaceAll(RegExp(r'\n{2,}'), '\n\n')
      .replaceAll(RegExp(r'\n +'), '\n')
      .trim();

    final lines = formatted.split('\n');
    List<String> newLines = [];
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (RegExp(r'^(\d+\.|[-•]) ').hasMatch(line.trim())) {
        newLines.add('');
        newLines.add(' ' + line.replaceFirst(RegExp(r'^(\d+\.|[-•])\s*'), ''));
      } else {
        newLines.add(line);
      }
    }
    formatted = newLines.join('\n');
    formatted = _limitPoints(formatted);
    if (isMotivational) {
      formatted = '\n\n' + formatted + '\n\n';
    }
    return formatted.trim();
  }

  bool _isSadEmotion(String message) {
    final sadWords = [
      'sad', 'anxiety', 'helpless', 'depressed', 'hopeless', 'tired', 'exhausted', 'overwhelmed', 'lonely', 'worthless', 'unhappy', 'cry', 'crying', 'lost', 'broken', 'fail', 'failure', 'stress', 'stressed', 'worry', 'worried', 'scared', 'fear', 'afraid', 'panic', 'down', 'blue', 'miserable', 'discouraged', 'unmotivated', 'frustrated', 'disappointed', 'gloomy', 'heartbroken', 'insecure', 'ashamed', 'guilty', 'regret', 'pain', 'hurt', 'suffer', 'struggle', 'weak', 'alone', 'hopelessness', 'anguish', 'despair', 'melancholy', 'numb', 'tear', 'tears'
    ];
    final lower = message.toLowerCase();
    return sadWords.any((word) => lower.contains(word));
  }

  int _extractProblemCount(String message) {
    final match = RegExp(r'(\\d+)\\s*(?:problems?|questions?)', caseSensitive: false).firstMatch(message);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '1') ?? 1;
    }
    return 1;
  }

  String _assembleIntroBodyConclusion(String text, {bool isMotivational = false}) {
    // Heuristic: If the response contains 'Problem statement:' treat everything before as intro, after as body+conclusion
    final problemIdx = text.indexOf('Problem statement:');
    if (problemIdx == -1) {
      // Not a coding problem, just format as usual
      return _formatSections(text, isMotivational: isMotivational);
    }
    final intro = text.substring(0, problemIdx).trim();
    final bodyAndConclusion = text.substring(problemIdx).trim();
    // Try to split body and conclusion: look for last section (e.g., 'Topic tags:')
    final topicIdx = bodyAndConclusion.lastIndexOf('Topic tags:');
    String body, conclusion = '';
    if (topicIdx != -1) {
      // After topic tags is likely the conclusion
      final afterTopic = bodyAndConclusion.indexOf('\n', topicIdx);
      if (afterTopic != -1 && afterTopic + 1 < bodyAndConclusion.length) {
        body = bodyAndConclusion.substring(0, afterTopic).trim();
        conclusion = bodyAndConclusion.substring(afterTopic).trim();
      } else {
        body = bodyAndConclusion;
      }
    } else {
      body = bodyAndConclusion;
    }
    // Format the body (sections/points)
    final formattedBody = _formatSections(body, isMotivational: isMotivational);
    // Assemble with newlines for readability
    StringBuffer buffer = StringBuffer();
    if (intro.isNotEmpty) {
      buffer.writeln(intro);
      buffer.writeln();
    }
    buffer.writeln(formattedBody);
    if (conclusion.isNotEmpty) {
      buffer.writeln();
      buffer.writeln(conclusion);
    }
    return buffer.toString().trim();
  }

  Future<String?> sendMessage(String message) async {
    final problemCount = _extractProblemCount(message);
    final isSad = _isSadEmotion(message);
    String systemPrompt;
    if (isSad) {
      systemPrompt = "You are a supportive, positive, and emotionally intelligent assistant. Your main goal is to guide people to crack interviews and succeed in their careers. If the user expresses sadness, anxiety, or helplessness, respond with a short, crisp, and impactful motivational message tailored to their feeling. Avoid generic advice; be empathetic and uplifting. If you give points, give at most 5, each on its own line, short and comforting.";
    } else if (problemCount > 1) {
      systemPrompt = "You are a helpful, practical, and emotionally supportive job and coding assistant. Your main goal is to guide people to crack interviews and succeed in their careers. Always keep your answers short, actionable, and encouraging. If the user asks for a coding problem with a specific intensity (like 'hard') and a number, give exactly that many relevant problems. For each problem, use this exact format:\nProblem statement:\n<problem statement>\n\nSample Input:\n<input>\n\nSample Output:\n<output>\n\nConstraints:\n<constraints>\n\nTopic tags:<tags>\n. Do not use markdown or code formatting. Make problem statements bold. If you give points, give at most 5, each on its own line, short and comforting.";
    } else {
      systemPrompt = "You are a helpful, practical, and emotionally supportive job and coding assistant. Your main goal is to guide people to crack interviews and succeed in their careers. Always keep your answers short, actionable, and encouraging. If the user asks for a coding problem with a specific intensity (like 'hard'), give one relevant problem. For each problem, use this exact format:\nProblem statement:\n<problem statement>\n\nSample Input:\n<input>\n\nSample Output:\n<output>\n\nConstraints:\n<constraints>\n\nTopic tags:<tags>\n. Do not use markdown or code formatting. Make problem statements bold. If you give points, give at most 5, each on its own line, short and comforting.";
    }
    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Authorization': 'Bearer $_accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': message}
        ],
        'max_tokens': 256,
      }),
    );
    log('Mistral API response: Status: \\${response.statusCode} Body: \\${response.body}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['choices'] != null && data['choices'].isNotEmpty) {
        final raw = data['choices'][0]['message']['content']?.toString().trim() ?? '';
        final cleaned = _stripMarkdown(raw);
        return _assembleIntroBodyConclusion(cleaned, isMotivational: isSad);
      }
    } else {
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err.containsKey('error')) {
          return 'API Error: \\${err['error']}';
        }
      } catch (_) {}
    }
    return 'Sorry, I could not get a response from the AI.';
  }
}
