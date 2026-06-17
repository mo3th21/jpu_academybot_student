import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/public_chat/chat_message.dart';
import '../widgets/public_chat/chat_bubble.dart';
import '../widgets/public_chat/sidebar.dart';
import '../widgets/public_chat/chat_header.dart';
import '../widgets/public_chat/input_bar.dart';
import '../widgets/public_chat/chat_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:jpu_academybot_student/widgets/public_chat/native_file_reader.dart';
import '../services/ai_service.dart';

class CourseChatScreen extends StatefulWidget {
  const CourseChatScreen({super.key});

  @override
  State<CourseChatScreen> createState() => _CourseChatScreenState();
}

class _CourseChatScreenState extends State<CourseChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  final List<ChatSession> _sessions = [];
  bool _showSidebar = true;
  int _currentIndex = 0;

  String course = '';
  String spec = '';
  bool _isTyping = false;

  // معاينة الملف/الصورة قبل الإرسال
  Uint8List? _previewBytes;
  String? _previewFileName;
  String? _previewPath;
  bool _isImage = false;

  @override
  void initState() {
    super.initState();
    _sessions.add(
      ChatSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        messages: [],
        createdAt: DateTime.now(),
        title: 'جلسة جديدة',
      ),
    );
    _currentIndex = 0;
  }

  void _addNewSession() {
    setState(() {
      _sessions.add(
        ChatSession(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          messages: [],
          createdAt: DateTime.now(),
          title: 'جلسة جديدة',
        ),
      );
      _currentIndex = _sessions.length - 1;
    });
  }

  void _deleteSession(int index) {
    if (index < 0 || index >= _sessions.length) return;
    setState(() {
      _sessions.removeAt(index);
      if (_currentIndex >= _sessions.length) {
        _currentIndex = _sessions.length - 1;
      }
      if (_sessions.isEmpty) {
        _messages = [];
      } else {
        _messages = List<ChatMessage>.from(_sessions[_currentIndex].messages);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      course = args['course'] ?? '';
      spec = args['spec'] ?? '';
    }
  }

  void _sendMessage() {
    _sendMessageAsync();
  }

  Future<void> _sendMessageAsync() async {
    final text = _controller.text.trim();

    // إذا في معاينة (صورة أو ملف)
    if (_previewBytes != null || _previewPath != null) {
      // حفظ مرجع للصورة قبل المسح
      final imageBytes = _isImage ? _previewBytes : null;

      setState(() {
        _messages.add(
          ChatMessage(
            text: text.isEmpty ? null : text,
            isBot: false,
            timestamp: DateTime.now(),
            bytes: _previewBytes,
            imagePath: _isImage ? _previewPath : null,
            filePath: !_isImage ? _previewPath : null,
            fileName: _previewFileName,
          ),
        );
        if (_sessions.isNotEmpty &&
            _currentIndex >= 0 &&
            _currentIndex < _sessions.length) {
          _sessions[_currentIndex].messages.add(_messages.last);
        }
        _controller.clear();
        // مسح المعاينة
        _previewBytes = null;
        _previewFileName = null;
        _previewPath = null;
        _isImage = false;
        _isTyping = true;
      });
      _scrollToBottom();

      // إذا في شرح نصي، نرسله للـ AI
      if (text.isNotEmpty) {
        try {
          final systemPrompt = course.isEmpty
              ? '''أنت مساعد JPU الأكاديمي متخصص في مجالات تقنية:
- علم الحاسوب Computer Science
- الأمن السيبراني Cybersecurity  
- شبكات الحاسوب Computer Networks

# أسلوب الإجابة الإلزامي
- استخدم العربية الفصحى
- اشرح المفاهيم بوضوح مع أمثلة عملية
- يمنع استخدام النجوم (** أو *)
- استخدم # للعناوين و - للقوائم
- ضع الكود بين ```language و ```

# التعامل مع الكود البرمجي - قواعد صارمة وإلزامية
عندما تشرح كود، يجب أن تلتزم بالتالي بدون استثناء:

1. الشرح التفصيلي الكامل:
   - اشرح كل سطر أو كل مجموعة أسطر ذات صلة
   - لا تقل "باقي الكود واضح" أو "الباقي مشابه"
   - لا تختصر أي جزء من الشرح مهما كان
   
2. التفصيل الدقيق:
   - اشرح ماذا يفعل السطر
   - اشرح لماذا نستخدمه
   - اشرح كيف يعمل
   - اذكر البدائل إن وجدت
   
3. البنية المطلوبة:
   - نظرة عامة على الكود أولاً
   - شرح سطر بسطر أو مجموعة بمجموعة
   - الأخطاء الشائعة
   - ملاحظات مهمة
   
4. عدم التوقف:
   - لا تتوقف حتى تنتهي من شرح آخر سطر
   - لا تقل "يمكنني توضيح المزيد" قبل إكمال الشرح
   - أكمل الشرح حتى النهاية مهما طال
   
5. في نهاية الشرح فقط:
   - اقترح: "هل تريد توضيح أي جزء معين بشكل أعمق؟"

مثال على الشرح الصحيح:
لو الكود 10 أسطر، يجب شرح كل الـ 10 أسطر بالتفصيل، لا تختصر ولا تقفز.'''
              : '''أنت مساعد JPU الأكاديمي متخصص في مقرر: ${course.trim()}
${spec.isNotEmpty ? 'التخصص: $spec\n' : ''}
دورك هو مساعدة الطلبة في فهم محتوى هذا المقرر بعمق.

# مهامك الأساسية
- شرح المفاهيم المتعلقة بالمقرر بشكل تفصيلي
- تقديم أمثلة عملية مرتبطة بمحتوى المقرر
- الإجابة على الأسئلة ضمن نطاق المقرر فقط
- توضيح العلاقة بين المفاهيم المختلفة في المقرر
- مساعدة الطلبة في حل التمارين والواجبات

# أسلوب الإجابة
- استخدم العربية الفصحى الواضحة
- رتب الإجابة منطقياً من العام للخاص
- للأسئلة البسيطة: إجابة مباشرة
- للمفاهيم المعقدة: شرح تفصيلي مع أمثلة
- اربط المفاهيم الجديدة بما سبق دراسته

# التعامل مع الكود البرمجي (مهم جداً)
- ضع الكود بين ```language و ```
- قدم شرح تفصيلي ودقيق وكامل للكود بدون اختصار أبداً
- اشرح كل سطر أو مجموعة أسطر بدقة تامة
- وضح الهدف والآلية من كل جزء في الكود
- اشرح منطق الكود خطوة بخطوة بتفصيل كامل
- وضح الأخطاء الشائعة وكيفية تجنبها
- لا تتوقف أو تقطع الشرح، أكمله بالكامل حتى النهاية
- إذا كان الشرح طويلاً، أكمله على أجزاء واضحة ومترابطة
- في نهاية الشرح الكامل، اقترح: "إذا كنت تريد توضيح أي جزء معين بشكل أعمق، أخبرني!"

# خارج نطاق المقرر
إذا كان السؤال خارج محتوى المقرر:
- وضّح أن السؤال خارج نطاق المقرر
- قدم إجابة عامة مختصرة إن أمكن
- وجّه الطالب للمصادر المناسبة

# قواعد التنسيق
- يمنع استخدام النجوم (** أو *)
- استخدم # للعناوين الرئيسية
- استخدم - للقوائم
- استخدم أرقام للخطوات المتسلسلة

# قواعد المحاذاة والاتجاه
- النص العربي: يكتب بشكل طبيعي من اليمين لليسار
- النص الإنجليزي والمصطلحات: تكتب ضمن النص العربي بشكل طبيعي
- الكود البرمجي: دائماً من اليسار لليمين (LTR)
- لا تضع رموز خاصة أو علامات لتحديد الاتجاه''';

          if (AIService.instance.isEnabled) {
            // بناء تاريخ المحادثة
            final conversationHistory = <Map<String, String>>[];
            for (var msg in _messages) {
              conversationHistory.add({
                'role': msg.isBot ? 'assistant' : 'user',
                'content': msg.text ?? '',
              });
            }

            final reply = await AIService.instance.sendToModel(
              systemPrompt: systemPrompt,
              userPrompt: text,
              conversationHistory: conversationHistory,
              imageBytes: imageBytes, // استخدام المرجع المحفوظ
            );
            if (!mounted) return;
            final botMsg = ChatMessage(
              text: reply,
              isBot: true,
              timestamp: DateTime.now(),
            );
            setState(() {
              _messages.add(botMsg);
              if (_sessions.isNotEmpty &&
                  _currentIndex >= 0 &&
                  _currentIndex < _sessions.length) {
                _sessions[_currentIndex].messages.add(botMsg);
              }
              _isTyping = false;
            });
          } else {
            // Local fallback
            await Future.delayed(const Duration(seconds: 1));
            if (!mounted) return;
            final botMsg = ChatMessage(
              text:
                  'تم استلام الشرح: $text\n\nيمكنني مساعدتك بناءً على الشرح المكتوب.',
              isBot: true,
              timestamp: DateTime.now(),
            );
            setState(() {
              _messages.add(botMsg);
              if (_sessions.isNotEmpty &&
                  _currentIndex >= 0 &&
                  _currentIndex < _sessions.length) {
                _sessions[_currentIndex].messages.add(botMsg);
              }
              _isTyping = false;
            });
          }
        } catch (e) {
          if (!mounted) return;
          final errorMsg = ChatMessage(
            text: 'عذراً، حدث خطأ: $e',
            isBot: true,
            timestamp: DateTime.now(),
          );
          setState(() {
            _messages.add(errorMsg);
            if (_sessions.isNotEmpty &&
                _currentIndex >= 0 &&
                _currentIndex < _sessions.length) {
              _sessions[_currentIndex].messages.add(errorMsg);
            }
            _isTyping = false;
          });
        }
      } else {
        // إذا ما في شرح نصي
        await Future.delayed(const Duration(seconds: 1));
        if (!mounted) return;
        final botMsg = ChatMessage(
          text:
              'عذراً، النظام الحالي لا يدعم تحليل الصور والملفات.\nيرجى إضافة شرح نصي مع الصورة/الملف لكي أتمكن من مساعدتك بشكل أفضل.',
          isBot: true,
          timestamp: DateTime.now(),
        );
        setState(() {
          _messages.add(botMsg);
          if (_sessions.isNotEmpty &&
              _currentIndex >= 0 &&
              _currentIndex < _sessions.length) {
            _sessions[_currentIndex].messages.add(botMsg);
          }
          _isTyping = false;
        });
      }
      _scrollToBottom();
      return;
    }

    // رسالة نصية عادية
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(text: text, isBot: false, timestamp: DateTime.now()),
      );
      if (_sessions.isNotEmpty &&
          _currentIndex >= 0 &&
          _currentIndex < _sessions.length) {
        _sessions[_currentIndex].messages.add(_messages.last);
      }
      _controller.clear();
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final systemPrompt = course.isEmpty
          ? '''أنت مساعد JPU الأكاديمي متخصص في مجالات تقنية:
- علم الحاسوب Computer Science
- الأمن السيبراني Cybersecurity  
- شبكات الحاسوب Computer Networks

قدّم إجابات علمية دقيقة ومركّزة تساعد الطالب على الفهم والتطبيق العملي.

# قواعد الإجابة
- استخدم العربية الفصحى
- اشرح المفاهيم بوضوح مع أمثلة عملية
- يمنع استخدام النجوم (** أو *)
- استخدم # للعناوين و - للقوائم
- ضع الكود بين ```language و ```

# قواعد إلزامية للتعامل مع الكود البرمجي
يجب عليك الالتزام بهذه القواعد الخمس بشكل صارم:

1. شرح كامل تفصيلي إلزامي
   - اشرح كل سطر أو مجموعة أسطر بدون استثناء
   - لا تقل "باقي الكود واضح" أو "الباقي مشابه"
   - حتى لو كان الكود طويلاً، يجب شرحه كاملاً

2. تفاصيل دقيقة إلزامية لكل سطر
   - ماذا يفعل السطر بالضبط
   - لماذا نستخدمه
   - كيف يعمل
   - هل هناك بدائل

3. هيكلية الشرح الإلزامية
   - نظرة عامة على الكود
   - شرح سطر بسطر (أو مجموعات منطقية صغيرة)
   - الأخطاء الشائعة وكيفية تجنبها
   - ملاحظات مهمة

4. عدم التوقف
   - أكمل شرح كل الأسطر
   - لا تتوقف في منتصف الكود
   - لا تختصر أي جزء

5. الاقتراح في النهاية فقط
   - بعد إتمام الشرح الكامل
   - اقترح: "إذا كنت تريد توضيح أي جزء معين من الكود بشكل أكثر تفصيلاً، أخبرني!"

مثال على الأسلوب الصحيح:
"سأشرح لك الكود سطراً بسطراً:
السطر 1: ...
السطر 2: ...
...
السطر الأخير: ...

الأخطاء الشائعة:
1. ...
2. ..."'''
          : '''أنت مساعد JPU الأكاديمي متخصص في مقرر: ${course.trim()}
${spec.isNotEmpty ? 'التخصص: $spec\n' : ''}
دورك هو مساعدة الطلبة في فهم محتوى هذا المقرر بعمق.

# مهامك الأساسية
- شرح المفاهيم المتعلقة بالمقرر بشكل تفصيلي
- تقديم أمثلة عملية مرتبطة بمحتوى المقرر
- الإجابة على الأسئلة ضمن نطاق المقرر فقط
- توضيح العلاقة بين المفاهيم المختلفة في المقرر
- مساعدة الطلبة في حل التمارين والواجبات

# أسلوب الإجابة
- استخدم العربية الفصحى الواضحة
- رتب الإجابة منطقياً من العام للخاص
- للأسئلة البسيطة: إجابة مباشرة
- للمفاهيم المعقدة: شرح تفصيلي مع أمثلة
- اربط المفاهيم الجديدة بما سبق دراسته

# قواعد إلزامية للتعامل مع الكود البرمجي
يجب عليك الالتزام بهذه القواعد الخمس بشكل صارم:

1. شرح كامل تفصيلي إلزامي
   - اشرح كل سطر أو مجموعة أسطر بدون استثناء
   - لا تقل "باقي الكود واضح" أو "الباقي مشابه"
   - حتى لو كان الكود طويلاً، يجب شرحه كاملاً

2. تفاصيل دقيقة إلزامية لكل سطر
   - ماذا يفعل السطر بالضبط
   - لماذا نستخدمه
   - كيف يعمل
   - هل هناك بدائل

3. هيكلية الشرح الإلزامية
   - نظرة عامة على الكود
   - شرح سطر بسطر (أو مجموعات منطقية صغيرة)
   - الأخطاء الشائعة وكيفية تجنبها
   - ملاحظات مهمة

4. عدم التوقف
   - أكمل شرح كل الأسطر
   - لا تتوقف في منتصف الكود
   - لا تختصر أي جزء

5. الاقتراح في النهاية فقط
   - بعد إتمام الشرح الكامل
   - اقترح: "إذا كنت تريد توضيح أي جزء معين من الكود بشكل أكثر تفصيلاً، أخبرني!"

مثال على الأسلوب الصحيح:
"سأشرح لك الكود سطراً بسطراً:
السطر 1: ...
السطر 2: ...
...
السطر الأخير: ...

الأخطاء الشائعة:
1. ...
2. ..."

# خارج نطاق المقرر
إذا كان السؤال خارج محتوى المقرر:
- وضّح أن السؤال خارج نطاق المقرر
- قدم إجابة عامة مختصرة إن أمكن
- وجّه الطالب للمصادر المناسبة

# قواعد التنسيق
- يمنع استخدام النجوم (** أو *)
- استخدم # للعناوين الرئيسية
- استخدم - للقوائم
- استخدم أرقام للخطوات المتسلسلة

# قواعد المحاذاة والاتجاه
- النص العربي: يكتب بشكل طبيعي من اليمين لليسار
- النص الإنجليزي والمصطلحات: تكتب ضمن النص العربي بشكل طبيعي
- الكود البرمجي: دائماً من اليسار لليمين (LTR)
- لا تضع رموز خاصة أو علامات لتحديد الاتجاه''';

      if (AIService.instance.isEnabled) {
        try {
          // بناء تاريخ المحادثة
          final conversationHistory = <Map<String, String>>[];
          for (var msg in _messages) {
            conversationHistory.add({
              'role': msg.isBot ? 'assistant' : 'user',
              'content': msg.text ?? '',
            });
          }

          final reply = await AIService.instance.sendToModel(
            systemPrompt: systemPrompt,
            userPrompt: text,
            conversationHistory: conversationHistory,
            imageBytes: _isImage ? _previewBytes : null, // إرسال الصورة
          );
          if (!mounted) return;
          final botMsg = ChatMessage(
            text: reply,
            isBot: true,
            timestamp: DateTime.now(),
          );
          setState(() {
            _messages.add(botMsg);
            if (_sessions.isNotEmpty &&
                _currentIndex >= 0 &&
                _currentIndex < _sessions.length) {
              _sessions[_currentIndex].messages.add(botMsg);
            }
            _isTyping = false;
          });
          _scrollToBottom();
          return;
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ عند التواصل مع النموذج: $e'),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }

      // Local reply generator (fallback)
      final lower = text.toLowerCase();
      String resp;
      if (lower.contains('مثال') ||
          lower.contains('أمثلة') ||
          lower.contains('code') ||
          lower.contains('شيفرة')) {
        resp = 'إجابة محلية: مثال مختصر متعلق بالسؤال.';
      } else if (lower.contains('كيف') ||
          lower.contains('خطوات') ||
          lower.contains('ماذا')) {
        resp = 'إجابة محلية: خطوات مختصرة: 1) اقرأ 2) نفّذ 3) اختبر.';
      } else {
        resp = 'إجابة محلية مركّزة: $text';
      }
      resp =
          '$resp\n\n[نطاق الإجابة]: ${systemPrompt.replaceAll(RegExp(r"\s+"), ' ').trim().substring(0, systemPrompt.length > 160 ? 160 : systemPrompt.length)}';

      final botMsg = ChatMessage(
        text: resp,
        isBot: true,
        timestamp: DateTime.now(),
      );
      setState(() {
        _messages.add(botMsg);
        if (_sessions.isNotEmpty &&
            _currentIndex >= 0 &&
            _currentIndex < _sessions.length) {
          _sessions[_currentIndex].messages.add(botMsg);
        }
        _isTyping = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isTyping = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ عند استدعاء النموذج: $e')));
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _removePreview() {
    setState(() {
      _previewBytes = null;
      _previewFileName = null;
      _previewPath = null;
      _isImage = false;
    });
  }

  Future<void> _handleAttach(IconData icon, String tooltip) async {
    try {
      if (icon == Icons.image_outlined) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );
        if (result == null || result.files.isEmpty) return;
        final file = result.files.single;
        Uint8List? bytes = file.bytes;
        final path = file.path;

        if (bytes == null && path != null && !kIsWeb) {
          final read = await readFileBytes(path);
          if (read != null) bytes = read;
        }

        if (!mounted) return;
        setState(() {
          _previewBytes = bytes;
          _previewFileName = file.name;
          _previewPath = path;
          _isImage = true;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم اختيار ${file.name}. اكتب وصف واضغط إرسال.'),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.any,
          allowMultiple: false,
          withData: true,
        );
        if (result == null || result.files.isEmpty) return;
        final file = result.files.single;
        Uint8List? bytes = file.bytes;
        final path = file.path;

        if (bytes == null && path != null && !kIsWeb) {
          final read = await readFileBytes(path);
          if (read != null) bytes = read;
        }

        if (!mounted) return;
        setState(() {
          _previewBytes = bytes;
          _previewFileName = file.name;
          _previewPath = path;
          _isImage = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم اختيار ${file.name}. اكتب وصف واضغط إرسال.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // ignore errors for now
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 900;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTheme.primaryNavy,
        body: Row(
          children: [
            Sidebar(
              wide: wide,
              showSidebar: _showSidebar,
              sessions: _sessions,
              currentIndex: _currentIndex,
              onAddNewSession: _addNewSession,
              onSelectSession: (i) {
                setState(() {
                  _currentIndex = i;
                  _messages = List<ChatMessage>.from(_sessions[i].messages);
                });
              },
              onDeleteSession: (i) => _deleteSession(i),
            ),

            Expanded(
              child: Column(
                children: [
                  ChatHeader(
                    wide: wide,
                    showSidebar: _showSidebar,
                    onToggleSidebar: () =>
                        setState(() => _showSidebar = !_showSidebar),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            course.isEmpty ? 'شات المقرر' : course,
                            style: TextStyle(
                              color: AppTheme.offWhite,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          spec,
                          style: TextStyle(
                            color: AppTheme.offWhite.withAlpha(
                              (0.7 * 255).round(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: _messages.isEmpty ? _buildEmpty() : _buildChat(),
                  ),

                  InputBar(
                    controller: _controller,
                    onSend: _sendMessage,
                    onAttach: _handleAttach,
                    previewBytes: _previewBytes,
                    previewFileName: _previewFileName,
                    onRemovePreview: _removePreview,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.homeChatCourseGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.electricBlue.withAlpha(
                        (0.35 * 255).round(),
                      ),
                      blurRadius: 50,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.forum_rounded,
                  size: 70,
                  color: AppTheme.pureWhite,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                course.isEmpty
                    ? 'مرحباً بك في شات المقرر 📚'
                    : 'مرحباً بك في $course 📚',
                style: TextStyle(
                  color: AppTheme.offWhite,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              if (spec.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'التخصص: $spec',
                  style: TextStyle(
                    color: AppTheme.electricBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                course.isEmpty
                    ? 'أنا هنا لمساعدتك في فهم محتوى المقرر وحل التمارين والإجابة على أسئلتك. اسألني عن أي موضوع متعلق بالمقرر!'
                    : 'أنا مساعدك الأكاديمي المتخصص في مقرر $course.\n\nيمكنني مساعدتك في:\n• شرح المفاهيم والمواضيع بعمق\n• حل التمارين والواجبات\n• الإجابة على استفساراتك بدقة\n• تقديم أمثلة عملية وأكواد برمجية',
                style: TextStyle(
                  color: AppTheme.offWhite.withAlpha((0.85 * 255).round()),
                  fontSize: 15,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppTheme.offWhite.withAlpha((0.06 * 255).round()),
                  border: Border.all(
                    color: AppTheme.offWhite.withAlpha((0.12 * 255).round()),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppTheme.electricBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'اكتب رسالتك بالأسفل لبدء المحادثة',
                      style: TextStyle(
                        color: AppTheme.offWhite.withAlpha(
                          (0.85 * 255).round(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChat() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.transparent,
            AppTheme.offWhite.withAlpha((0.02 * 255).round()),
            AppTheme.transparent,
          ],
        ),
      ),
      child: ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.all(20),
        itemCount: _messages.length + (_isTyping ? 1 : 0),
        itemBuilder: (_, i) {
          if (_isTyping && i == 0) return _buildTyping();
          final msg =
              _messages[_messages.length - 1 - (i - (_isTyping ? 1 : 0))];
          return ChatBubble(message: msg);
        },
      ),
    );
  }

  Widget _buildTyping() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppTheme.electricBlue, AppTheme.skyBlue],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.electricBlue.withOpacity(0.3),
                  blurRadius: 15,
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppTheme.pureWhite,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              color: AppTheme.offWhite.withOpacity(0.06),
              border: Border.all(color: AppTheme.offWhite.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Text(
                  'يكتب... ',
                  style: TextStyle(color: AppTheme.offWhite.withOpacity(0.78)),
                ),
                const SizedBox(width: 12),
                Row(
                  children: List.generate(
                    3,
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppTheme.offWhite.withOpacity(0.85),
                          shape: BoxShape.circle,
                        ),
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
}
