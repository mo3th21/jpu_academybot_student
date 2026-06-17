// lib/services/ai_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;

class AIService {
  AIService._();
  static final AIService instance = AIService._();

  String? _apiKey;
  String? _proxyUrl;

  Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
      final envKey = dotenv.env['OPENAI_API_KEY'];
      final envProxy = dotenv.env['CORS_PROXY_URL'];

      if (envKey != null && envKey.isNotEmpty && envKey.startsWith('sk-')) {
        _apiKey = envKey;
      }
      if (envProxy != null && envProxy.isNotEmpty) {
        _proxyUrl = envProxy;
      }
    } catch (e) {}
  }

  // Consider configured if we have a local API key (for native) OR a proxy URL (for web)
  bool get isConfigured =>
      (_apiKey != null && _apiKey!.startsWith('sk-')) ||
      (_proxyUrl != null && _proxyUrl!.isNotEmpty);
  bool get isEnabled => isConfigured;

  Future<String> sendToModel({
    required String systemPrompt,
    required String userPrompt,
    List<Map<String, String>>? conversationHistory,
    Uint8List? imageBytes, // دعم الصور
  }) async {
    if (!isConfigured) {
      throw Exception('AIService not configured');
    }

    // بناء رسائل المحادثة
    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': systemPrompt},
    ];

    // إضافة تاريخ المحادثة (آخر 10 رسائل للحفاظ على السياق)
    if (conversationHistory != null && conversationHistory.isNotEmpty) {
      final recentHistory = conversationHistory.length > 10
          ? conversationHistory.sublist(conversationHistory.length - 10)
          : conversationHistory;
      messages.addAll(recentHistory);
    }

    // إضافة السؤال الحالي مع الصورة إن وجدت
    if (imageBytes != null) {
      // تحويل الصورة لـ base64
      final base64Image = base64Encode(imageBytes);
      messages.add({
        'role': 'user',
        'content': [
          {'type': 'text', 'text': userPrompt},
          {
            'type': 'image_url',
            'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
          },
        ],
      });
    } else {
      messages.add({'role': 'user', 'content': userPrompt});
    }

    final requestBody = {
      'model': 'gpt-4o-mini', // أسرع وأرخص من GPT-4
      'messages': messages,
      'max_tokens': 3000, // للشرح المفصل والكامل
      'temperature': 0.3, // توازن بين الدقة والإبداع
      'top_p': 0.95,
      'frequency_penalty': 0.0,
      'presence_penalty': 0.0,
    };

    try {
      if (kIsWeb) {
        // على الويب، يجب استخدام الـ proxy
        if (_proxyUrl != null && _proxyUrl!.isNotEmpty) {
          return await _useProxy(_proxyUrl!, requestBody);
        } else {
          throw Exception('CORS proxy URL not configured for web platform');
        }
      } else {
        // على الموبايل، استخدام API مباشرة
        const apiUrl = 'https://api.openai.com/v1/chat/completions';
        final headers = {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        };
        return await _makeDirectRequest(
          apiUrl,
          headers,
          jsonEncode(requestBody),
        );
      }
    } catch (e) {
      print('❌ API Error: $e');
      throw Exception('Failed to connect: ${e.toString()}');
    }
  }

  Future<String> _useProxy(
    String proxyUrl,
    Map<String, dynamic> requestBody,
  ) async {
    // أرسل API key مع الطلب للـ proxy
    final body = jsonEncode({'apiKey': _apiKey, ...requestBody});

    print('🚀 Sending to proxy (150s timeout)...');

    try {
      final response = await http
          .post(
            Uri.parse(proxyUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(
            const Duration(seconds: 150),
            onTimeout: () {
              throw TimeoutException('Request took too long (150s)');
            },
          );

      return _handleResponse(response);
    } catch (e) {
      print('⚠️ Proxy request failed: $e');
      if (e.toString().contains('500')) {
        throw Exception('الخادم مشغول. حاول مرة أخرى');
      }
      throw Exception('فشل الاتصال: ${e.toString()}');
    }
  }

  Future<String> _makeDirectRequest(
    String url,
    Map<String, String> headers,
    String body,
  ) async {
    print('📤 Sending request to DeepSeek...');

    final response = await http
        .post(Uri.parse(url), headers: headers, body: body)
        .timeout(const Duration(seconds: 90));

    return _handleResponse(response);
  }

  String _handleResponse(http.Response response) {
    print('📥 Response status: ${response.statusCode}');

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final content = jsonResponse['choices']?[0]?['message']?['content'];

      if (content != null && content is String) {
        return content;
      }
      throw Exception('Invalid response format');
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key');
    } else if (response.statusCode == 429) {
      throw Exception('Rate limit exceeded');
    } else {
      throw Exception('API error ${response.statusCode}: ${response.body}');
    }
  }
}
