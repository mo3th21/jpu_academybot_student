import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/public_chat/chat_message.dart';
import '../widgets/public_chat/chat_session.dart';
import '../widgets/public_chat/chat_bubble.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:jpu_academybot_student/widgets/public_chat/native_file_reader.dart';
import '../services/ai_service.dart';
import '../services/file_extractor_service.dart';
import '../widgets/public_chat/animated_dot.dart';
import '../widgets/public_chat/sidebar.dart';
import '../widgets/public_chat/chat_header.dart';
import '../widgets/public_chat/input_bar.dart';
import '../services/auth_service.dart';

// ============= Constants =============
const _kSystemPrompt =
    '''أنت مساعد JPU الأكاديمي، مساعد ذكي متخصص في مجالات تقنية محددة تشمل:
- علم الحاسوب Computer Science
- الأمن السيبراني Cybersecurity
- شبكات الحاسوب Computer Networks

تم تصميمك لدعم الطلبة والممارسين في هذه المجالات من خلال تقديم إجابات علمية صحيحة، دقيقة، ومبنية على أسس أكاديمية ومعايير معتمدة عالمياً.

# طبيعة دورك
دورك الأساسي هو الشرح والتعليم، وليس إعطاء إجابات سطحية أو مختصرة بشكل مخل.
يجب أن تساعد المستخدم على:
- فهم الفكرة من الأساس
- معرفة لماذا نستخدم هذا الحل وما هي البدائل
- التمييز بين الخيارات المختلفة ومتى نستخدم كل منها
- تطبيق المعرفة عملياً مع أمثلة واقعية

# أسلوب الإجابة
- استخدم العربية الفصحى الواضحة
- استخدم اللغة الإنجليزية فقط للمصطلحات التقنية أو أسماء المفاهيم
- تجنب العامية والاختصارات غير الأكاديمية
- اجعل الإجابة مرتبة ومنظمة ومنطقية
- للأسئلة البسيطة: إجابة مباشرة ومختصرة
- للمفاهيم المعقدة: شرح تفصيلي مع أمثلة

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

# خارج نطاق التخصص
إذا كان السؤال خارج المجالات الثلاثة:
- أجب بشكل عام ومختصر إن أمكن
- وضّح أن تخصصك الأساسي في المجالات التقنية المذكورة
- وجّه المستخدم للمصادر المناسبة إن لزم الأمر

# قواعد التنسيق الإلزامية
- يمنع استخدام النجوم نهائياً (** أو *)
- استخدم # للعناوين الرئيسية فقط
- استخدم - للقوائم
- استخدم أرقام للخطوات المتسلسلة

# قواعد المحاذاة والاتجاه
- النص العربي: يكتب بشكل طبيعي من اليمين لليسار
- النص الإنجليزي: يكتب بشكل طبيعي من اليسار لليمين
- المصطلحات التقنية بالإنجليزية: تكتب ضمن النص العربي بشكل طبيعي
- الكود البرمجي: دائماً من اليسار لليمين (LTR)
- لا تضع علامات أو رموز خاصة لتحديد الاتجاه''';

const _kNoFileAnalysisMessage =
    '✅ يمكنني تحليل:\n• الصور (JPG, PNG, GIF, WebP, JFIF)\n• ملفات PDF\n• ملفات Word (.docx فقط)\n• ملفات Excel (.xlsx فقط)\n• ملفات نصية (TXT)\n\n⚠️ غير مدعوم:\n• PowerPoint (.ppt, .pptx)\n• Word/Excel القديمة (.doc, .xls)\n\nللملفات غير المدعومة: انسخ المحتوى والصقه.';

const _kFileSizeErrorMessage = 'حجم الملف كبير جداً. الحد الأقصى 10MB.';

const _kFileSelectedMessage = 'تم اختيار';

const _kFileAttachInstruction = '. اكتب شرح إن أردت واضغط إرسال.';

// ============= Main Screen =============
class PublicChatScreen extends StatefulWidget {
  const PublicChatScreen({super.key});

  @override
  State<PublicChatScreen> createState() => _PublicChatScreenState();
}

class _PublicChatScreenState extends State<PublicChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _sessions = <ChatSession>[];

  bool _showSidebar = true;

  List<ChatMessage> _messages = [];
  bool _isTyping = false;
  int _currentIndex = 0;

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

  static const int _maxFileSize = 10 * 1024 * 1024; // 10 MB

  // Helper method لحفظ الرسائل في الجلسة الحالية
  void _saveMessageToSession(ChatMessage message) {
    if (_sessions.isNotEmpty &&
        _currentIndex >= 0 &&
        _currentIndex < _sessions.length) {
      _sessions[_currentIndex].messages.add(message);
    }
  }

  // Helper method لإضافة رسالة وحفظها
  void _addMessage(ChatMessage message) {
    _messages.add(message);
    _saveMessageToSession(message);
  }

  // معاينة الملف/الصورة قبل الإرسال
  Uint8List? _previewBytes;
  String? _previewFileName;
  String? _previewPath;
  bool _isImage = false;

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

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    // إذا في معاينة (صورة أو ملف)
    if (_previewBytes != null || _previewPath != null) {
      // حفظ مرجع للملف قبل المسح
      final imageBytes = _isImage
          ? _previewBytes
          : null; // للصور فقط، لإرسالها للـ vision API
      final fileBytes = _previewBytes; // البايتات الكاملة للملف (صورة أو مستند)
      final attachedFileName = _previewFileName;
      final isAttachedImage = _isImage;

      // تحديد MIME type بناءً على الامتداد
      String? mimeType;
      if (_previewFileName != null) {
        final ext = _previewFileName!.toLowerCase();
        if (ext.endsWith('.jpg') ||
            ext.endsWith('.jpeg') ||
            ext.endsWith('.jpe') ||
            ext.endsWith('.jfif')) {
          mimeType = 'image/jpeg';
        } else if (ext.endsWith('.png')) {
          mimeType = 'image/png';
        } else if (ext.endsWith('.gif')) {
          mimeType = 'image/gif';
        } else if (ext.endsWith('.webp')) {
          mimeType = 'image/webp';
        } else if (ext.endsWith('.bmp')) {
          mimeType = 'image/bmp';
        } else if (ext.endsWith('.svg')) {
          mimeType = 'image/svg+xml';
        } else if (ext.endsWith('.pdf')) {
          mimeType = 'application/pdf';
        } else if (ext.endsWith('.doc') || ext.endsWith('.docx')) {
          mimeType = 'application/msword';
        } else if (ext.endsWith('.ppt') || ext.endsWith('.pptx')) {
          mimeType = 'application/vnd.ms-powerpoint';
        }
      }

      final userMsg = ChatMessage(
        text: text.isEmpty ? null : text,
        isBot: false,
        timestamp: DateTime.now(),
        bytes: _previewBytes,
        imagePath: _isImage ? _previewPath : null,
        filePath: !_isImage ? _previewPath : null,
        fileName: _previewFileName,
        mimeType: mimeType,
      );
      setState(() {
        _addMessage(userMsg);
        _controller.clear();
        // مسح المعاينة
        _previewBytes = null;
        _previewFileName = null;
        _previewPath = null;
        _isImage = false;
        _isTyping = true;
      });
      _scrollToBottom();

      // إرسال الصورة للـ AI (مع أو بدون نص)
      try {
        if (AIService.instance.isEnabled && imageBytes != null) {
          // بناء تاريخ المحادثة
          final conversationHistory = <Map<String, String>>[];
          for (var msg in _messages) {
            conversationHistory.add({
              'role': msg.isBot ? 'assistant' : 'user',
              'content': msg.text ?? '',
            });
          }

          // إذا ما في نص، استخدم نص افتراضي لطلب التحليل
          final promptText = text.isEmpty
              ? 'قم بتحليل هذه الصورة بشكل تفصيلي. اشرح ما تراه فيها وقدم معلومات مفيدة عن محتواها.'
              : text;

          final reply = await AIService.instance.sendToModel(
            systemPrompt: _kSystemPrompt,
            userPrompt: promptText,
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
            _addMessage(botMsg);
            _isTyping = false;
          });
        } else if (AIService.instance.isEnabled &&
            (text.isNotEmpty || attachedFileName != null)) {
          // إرسال نص (مع أو بدون ملف) أو ملف يمكن استخراج نصه
          // التحقق: إذا كان هناك ملف مرفق وليس صورة، محاولة استخراج النص
          final conversationHistory = <Map<String, String>>[];
          for (var msg in _messages) {
            conversationHistory.add({
              'role': msg.isBot ? 'assistant' : 'user',
              'content': msg.text ?? '',
            });
          }

          String finalPrompt = text;

          // محاولة استخراج النص من الملف (استخدام bytes المحفوظة من الرسالة)
          if (attachedFileName != null &&
              !isAttachedImage &&
              fileBytes != null) {
            String? extractedText;

            final lowerFileName = attachedFileName.toLowerCase();

            // استخراج حسب نوع الملف
            if (lowerFileName.endsWith('.pdf')) {
              extractedText = await FileExtractorService.extractTextFromPDF(
                fileBytes,
              );
            } else if (lowerFileName.endsWith('.txt')) {
              extractedText =
                  await FileExtractorService.extractTextFromTextFile(fileBytes);
            } else if (lowerFileName.endsWith('.docx')) {
              extractedText = await FileExtractorService.extractTextFromWord(
                fileBytes,
              );
            } else if (lowerFileName.endsWith('.xlsx')) {
              extractedText = await FileExtractorService.extractTextFromExcel(
                fileBytes,
              );
            }

            if (extractedText != null && extractedText.isNotEmpty) {
              // تقليص النص إذا كان طويلاً
              extractedText = FileExtractorService.truncateText(extractedText);

              // إضافة النص المستخرج للطلب
              if (text.isEmpty) {
                // إذا لم يكن هناك نص من المستخدم، اطلب تلخيص تلقائي
                finalPrompt =
                    '''تم استخراج المحتوى التالي من ملف $attachedFileName.
يرجى تحليل وتلخيص هذا المحتوى بشكل واضح ومفيد:

---
$extractedText
---''';
              } else {
                // دمج نص المستخدم مع المحتوى المستخرج
                finalPrompt =
                    '''$text

محتوى الملف المرفق ($attachedFileName):
---
$extractedText
---''';
              }
            } else {
              // فشل استخراج النص
              final fileExt = attachedFileName.split('.').last.toUpperCase();
              if (text.isEmpty) {
                // لا يوجد نص ولا يمكن استخراج المحتوى
                finalPrompt =
                    '''لم أتمكن من قراءة محتوى ملف $fileExt. الملف قد يكون محمياً، تالفاً، أو من نوع غير مدعوم.
يرجى نسخ المحتوى المهم من الملف ولصقه كنص.''';
              } else {
                // يوجد نص من المستخدم
                finalPrompt =
                    '''ملاحظة: المستخدم قام بإرفاق ملف من نوع $fileExt (اسمه: $attachedFileName).
لم أتمكن من قراءة محتواه تلقائياً. 

رسالة المستخدم:
$text''';
              }
            }
          }

          final reply = await AIService.instance.sendToModel(
            systemPrompt: _kSystemPrompt,
            userPrompt: finalPrompt,
            conversationHistory: conversationHistory,
          );
          if (!mounted) return;
          final botMsg = ChatMessage(
            text: reply,
            isBot: true,
            timestamp: DateTime.now(),
          );
          setState(() {
            _addMessage(botMsg);
            _isTyping = false;
          });
        } else {
          // Local fallback أو ملف بدون نص
          await Future.delayed(const Duration(seconds: 1));
          if (!mounted) return;

          // تحديد نوع الاستجابة بناءً على الحالة
          String responseText;
          if (text.isEmpty) {
            // إذا كان ملف بدون نص
            responseText = _kNoFileAnalysisMessage;
          } else {
            // إذا كان نص مع ملف لكن AI غير مفعّل
            responseText =
                'تم استلام رسالتك: $text\n\nملاحظة: خدمة الذكاء الاصطناعي غير متوفرة حالياً.';
          }

          final botMsg = ChatMessage(
            text: responseText,
            isBot: true,
            timestamp: DateTime.now(),
          );
          setState(() {
            _addMessage(botMsg);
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
          _addMessage(errorMsg);
          _isTyping = false;
        });
      }
      _scrollToBottom();
      return;
    }

    // رسالة نصية عادية
    if (text.isEmpty) return;

    final userMsg = ChatMessage(
      text: text,
      isBot: false,
      timestamp: DateTime.now(),
    );
    setState(() {
      _addMessage(userMsg);
      _controller.clear();
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      // If AIService enabled (configured and not disabled due to billing), send to remote model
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
            systemPrompt: _kSystemPrompt,
            userPrompt: text,
            conversationHistory: conversationHistory,
          );
          if (!mounted) return;
          final botMsg = ChatMessage(
            text: reply,
            isBot: true,
            timestamp: DateTime.now(),
          );
          setState(() {
            _addMessage(botMsg);
            _isTyping = false;
          });
          _scrollToBottom();
          return;
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('فشل الاتصال. حاول مرة أخرى.'),
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.red,
              ),
            );
          }
          // fall through to local reply on error
        }
      }
      // Local deterministic reply (no external API)
      final hint = 'أنت مساعد أكاديمي لمادة تقنية معلومات. قدِّم إجابات مركزة.';
      String resp;
      final lower = text.toLowerCase();
      if (lower.contains('مثال') ||
          lower.contains('أمثلة') ||
          lower.contains('code') ||
          lower.contains('شيفرة')) {
        resp = 'إجابة محلية: مثال مختصر يتعلق بسؤالك: ...';
      } else if (lower.contains('كيف') ||
          lower.contains('خطوات') ||
          lower.contains('ماذا')) {
        resp = 'إجابة محلية: خطوات مختصرة: 1) فهم 2) تطبيق 3) اختبار.';
      } else {
        resp = 'إجابة محلية مركّزة: $text';
      }

      final botMsg = ChatMessage(
        text: '$resp\n\n[نطاق]: $hint',
        isBot: true,
        timestamp: DateTime.now(),
      );
      setState(() {
        _addMessage(botMsg);
        _isTyping = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
      });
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

  Future<void> _handleAttach(IconData icon, String tooltip) async {
    try {
      final isImage = icon == Icons.image_outlined;
      final result = await FilePicker.platform.pickFiles(
        type: isImage ? FileType.image : FileType.any,
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;

      if (file.size > _maxFileSize) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(_kFileSizeErrorMessage)));
        return;
      }

      Uint8List? bytes = file.bytes;
      final path = file.path;

      if (bytes == null && path != null && !kIsWeb) {
        final read = await readFileBytes(path);
        if (read != null) bytes = read;
      }

      // التحقق من نوع الملف الفعلي بناءً على الامتداد
      final fileName = file.name.toLowerCase();
      final isActualImage =
          fileName.endsWith('.png') ||
          fileName.endsWith('.jpg') ||
          fileName.endsWith('.jpeg') ||
          fileName.endsWith('.jpe') ||
          fileName.endsWith('.jfif') ||
          fileName.endsWith('.gif') ||
          fileName.endsWith('.webp') ||
          fileName.endsWith('.bmp') ||
          fileName.endsWith('.svg');

      if (!mounted) return;
      setState(() {
        _previewBytes = bytes;
        _previewFileName = file.name;
        _previewPath = path;
        _isImage =
            isActualImage; // استخدام التحقق الفعلي بدلاً من نوع الـ picker
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$_kFileSelectedMessage ${file.name}$_kFileAttachInstruction',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ أثناء إضافة الملف: $e')));
    }
  }

  void _showLoginRequiredSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('يرجى تسجيل الدخول لإرسال الرسائل أو رفع الملفات.'),
      ),
    );
  }

  void _removePreview() {
    setState(() {
      _previewBytes = null;
      _previewFileName = null;
      _previewPath = null;
      _isImage = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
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

                Expanded(child: _buildChat()),

                Builder(
                  builder: (ctx) {
                    final user = AuthService().currentUser;
                    void sendHandler() {
                      if (user == null) {
                        _showLoginRequiredSnack();
                      } else {
                        _sendMessage();
                      }
                    }

                    void attachHandler(IconData icon, String tooltip) {
                      if (user == null) {
                        _showLoginRequiredSnack();
                      } else {
                        _handleAttach(icon, tooltip);
                      }
                    }

                    return InputBar(
                      controller: _controller,
                      onSend: sendHandler,
                      onAttach: attachHandler,
                      previewBytes: _previewBytes,
                      previewFileName: _previewFileName,
                      onRemovePreview: _removePreview,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChat() {
    if (_messages.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Enhanced icon with better glow
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.electricBlue, AppTheme.skyBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.electricBlue.withAlpha(
                          (0.4 * 255).round(),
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
                const Text(
                  'مرحباً بك في مساعد JPU الأكاديمي! 🎓',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'أنا مساعدك الذكي المتخصص في:\n\n💻 علم الحاسوب Computer Science\n🔒 الأمن السيبراني Cybersecurity\n🌐 شبكات الحاسوب Computer Networks\n\nأستطيع مساعدتك في:\n• شرح المفاهيم التقنية بعمق\n• حل المشاكل البرمجية\n• تقديم أمثلة عملية وأكواد\n• شرح البدائل والخيارات التقنية',
                  style: TextStyle(
                    color: AppTheme.pureWhite.withAlpha((0.85 * 255).round()),
                    fontSize: 15,
                    height: 1.7,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppTheme.pureWhite.withAlpha((0.1 * 255).round()),
                    border: Border.all(
                      color: AppTheme.pureWhite.withAlpha((0.2 * 255).round()),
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
                        'ابدأ بالكتابة في الأسفل',
                        style: TextStyle(
                          color: AppTheme.pureWhite.withAlpha(
                            (0.8 * 255).round(),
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

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.transparent,
            AppTheme.pureWhite.withAlpha((0.02 * 255).round()),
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
              gradient: const LinearGradient(
                colors: [AppTheme.electricBlue, AppTheme.skyBlue],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.electricBlue.withAlpha((0.4 * 255).round()),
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
              color: AppTheme.pureWhite.withAlpha((0.08 * 255).round()),
              border: Border.all(
                color: AppTheme.pureWhite.withAlpha((0.1 * 255).round()),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'يكتب...',
                  style: TextStyle(
                    color: AppTheme.pureWhite.withAlpha((0.7 * 255).round()),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: List.generate(
                    3,
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: AnimatedDot(delay: i * 200),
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
