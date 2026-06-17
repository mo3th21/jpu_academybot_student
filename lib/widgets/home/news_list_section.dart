import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';

import '../../models/news.dart';

class NewsListSection extends StatefulWidget {
  const NewsListSection({super.key});

  @override
  State<NewsListSection> createState() => _NewsListSectionState();
}

class _NewsListSectionState extends State<NewsListSection> {
  final ScrollController _newsScrollController = ScrollController();
  final Map<String, Future<String?>> _imageUrlFutures = {};
  Timer? _newsAutoScrollTimer;
  bool _autoScrollStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduleAutoScroll();
    });
  }

  void _scheduleAutoScroll() {
    if (!mounted || _autoScrollStarted) {
      return;
    }

    if (!_newsScrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scheduleAutoScroll();
      });
      return;
    }

    _autoScrollStarted = true;
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _startAutoScroll();
      }
    });
  }

  Future<String?> _resolveImageUrl(String? rawUrl) {
    final cacheKey = rawUrl?.trim() ?? '';
    if (cacheKey.isEmpty) {
      return Future.value(null);
    }

    if (_imageUrlFutures.containsKey(cacheKey)) {
      return _imageUrlFutures[cacheKey]!;
    }

    final future = _resolveImageUrlInternal(cacheKey);
    _imageUrlFutures[cacheKey] = future;
    return future;
  }

  Future<String?> _resolveImageUrlInternal(String url) async {
    final trimmedUrl = url.trim();
    if (trimmedUrl.isEmpty) {
      return null;
    }

    if (trimmedUrl.startsWith('http')) {
      final canonicalUrl = _canonicalizeFirebaseStorageUrl(trimmedUrl);
      final canonicalUri = Uri.tryParse(canonicalUrl);

      if (canonicalUri != null) {
        final hostIsFirebase =
            canonicalUri.host.contains('firebasestorage.googleapis.com') ||
            canonicalUri.host.contains('firebasestorage.app');
        final hasDownloadToken = canonicalUri.queryParameters.containsKey(
          'token',
        );

        if (hostIsFirebase && hasDownloadToken) {
          return canonicalUrl;
        }

        try {
          final ref = firebase_storage.FirebaseStorage.instance.refFromURL(
            canonicalUrl,
          );
          final refreshed = await ref.getDownloadURL();
          if (refreshed.isNotEmpty) {
            return refreshed;
          }
        } catch (error) {
          debugPrint('⚠️ Unable to resolve via refFromURL: $error');
        }

        final refreshed = await _maybeRefreshFirebaseDownloadUrl(canonicalUrl);
        return refreshed ?? canonicalUrl;
      }

      return canonicalUrl;
    }

    try {
      if (trimmedUrl.startsWith('gs://')) {
        final ref = firebase_storage.FirebaseStorage.instance.refFromURL(
          trimmedUrl,
        );
        return await ref.getDownloadURL();
      }

      final ref = firebase_storage.FirebaseStorage.instance.ref(trimmedUrl);
      return await ref.getDownloadURL();
    } catch (error) {
      debugPrint('⚠️ Failed to resolve image URL ($trimmedUrl): $error');
      final fallback = _getImageUrl(trimmedUrl);
      return fallback.isEmpty ? null : fallback;
    }
  }

  String _canonicalizeFirebaseStorageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return url;
    }

    if (uri.host.contains('firebasestorage.googleapis.com') ||
        uri.host.contains('firebasestorage.app')) {
      return url;
    }

    if (uri.host == 'storage.googleapis.com' && uri.pathSegments.length >= 4) {
      final bucketIndex = uri.pathSegments.indexOf('b');
      final objectIndex = uri.pathSegments.indexOf('o');
      if (bucketIndex != -1 &&
          objectIndex != -1 &&
          objectIndex + 1 < uri.pathSegments.length) {
        final bucket = uri.pathSegments[bucketIndex + 1];
        final object = uri.pathSegments.sublist(objectIndex + 1).join('/');
        final newUri = Uri(
          scheme: 'https',
          host: 'firebasestorage.googleapis.com',
          pathSegments: ['v0', 'b', bucket, 'o', object],
          query: uri.query,
        );
        return newUri.toString();
      }
    }

    return url;
  }

  Future<String?> _maybeRefreshFirebaseDownloadUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return null;
    }

    final isFirebaseHost =
        uri.host.contains('firebasestorage.googleapis.com') ||
        uri.host.contains('firebasestorage.app');
    if (!isFirebaseHost) {
      return null;
    }

    if (uri.queryParameters.containsKey('token')) {
      return null;
    }

    final segments = uri.pathSegments;
    final bucketIndex = segments.indexOf('b');
    final objectIndex = segments.indexOf('o');
    if (bucketIndex == -1 ||
        objectIndex == -1 ||
        objectIndex + 1 >= segments.length) {
      return null;
    }

    final bucket = segments[bucketIndex + 1];
    final objectEncoded = segments[objectIndex + 1];
    final objectPath = Uri.decodeComponent(objectEncoded);

    try {
      final storage = firebase_storage.FirebaseStorage.instanceFor(
        bucket: bucket,
      );
      final ref = storage.ref(objectPath);
      return await ref.getDownloadURL();
    } catch (error) {
      debugPrint(
        '⚠️ Failed to refresh Firebase Storage URL ($objectPath): $error',
      );
      return null;
    }
  }

  void _startAutoScroll() {
    _newsAutoScrollTimer?.cancel();
    _newsAutoScrollTimer = Timer.periodic(const Duration(milliseconds: 50), (
      timer,
    ) {
      if (!mounted || !_newsScrollController.hasClients) {
        return;
      }

      final position = _newsScrollController.position;
      final maxScroll = position.maxScrollExtent;

      if (maxScroll <= 0) {
        return;
      }

      final current = position.pixels;
      final next = current + 1.2;

      if (next >= maxScroll) {
        try {
          _newsScrollController.jumpTo(0);
        } catch (_) {}
      } else {
        try {
          _newsScrollController.jumpTo(next);
        } catch (_) {}
      }
    });
  }

  @override
  void dispose() {
    _newsAutoScrollTimer?.cancel();
    _newsScrollController.dispose();
    super.dispose();
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  String _getImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';

    print('🔍 Original URL: $url');

    if (url.contains('firebasestorage.app') ||
        url.contains('storage.googleapis.com')) {
      print('✅ Using full URL: $url');
      return url;
    }

    String cleanUrl = url;
    if (url.startsWith('gs://')) {
      cleanUrl = url.replaceFirst('gs://', '');
      final parts = cleanUrl.split('/');
      if (parts.length > 1) {
        final bucket = parts[0];
        final path = parts.sublist(1).join('/');
        final encodedPath = Uri.encodeComponent(path);
        final finalUrl =
            'https://firebasestorage.googleapis.com/v0/b/$bucket/o/$encodedPath?alt=media';
        print('✅ Converted gs:// URL to: $finalUrl');
        return finalUrl;
      }
    }

    print('⚠️ Returning original URL: $url');
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFDCB6E), Color(0xFFFD79A8)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFDCB6E).withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.newspaper_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'أهم الأخبار',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('news')
                .orderBy('timestamp', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'حدث خطأ في تحميل الأخبار',
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFDCB6E)),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد أخبار حالياً',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 16,
                    ),
                  ),
                );
              }

              final newsList = snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return News.fromMap(data);
              }).toList();

              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scheduleAutoScroll();
              });

              return SizedBox(
                height: 420,
                child: ListView.builder(
                  controller: _newsScrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: newsList.length,
                  itemBuilder: (context, index) {
                    final news = newsList[index];
                    final colors = [
                      const Color(0xFF00B894),
                      const Color(0xFF6C5CE7),
                      const Color(0xFFFF7675),
                      const Color(0xFF00CEC9),
                      const Color(0xFFFDCB6E),
                    ];

                    return Padding(
                      padding: EdgeInsets.only(
                        right: index == 0 ? 0 : 20,
                        left: index == newsList.length - 1 ? 0 : 0,
                      ),
                      child: FutureBuilder<String?>(
                        future: _resolveImageUrl(news.imageUrl),
                        builder: (context, snapshot) {
                          final resolvedUrl =
                              snapshot.data ?? _getImageUrl(news.imageUrl);
                          final isLoadingImage =
                              snapshot.connectionState ==
                                  ConnectionState.waiting &&
                              snapshot.data == null;

                          return _buildNewsCard(
                            title: news.title,
                            description: news.text,
                            date: _formatTimestamp(news.timestamp),
                            imageUrl: resolvedUrl,
                            color: colors[index % colors.length],
                            isHovered: false,
                            isImageLoading: isLoadingImage,
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNewsCard({
    required String title,
    required String description,
    required String date,
    String? imageUrl,
    required Color color,
    bool isHovered = false,
    bool isImageLoading = false,
  }) {
    return Container(
      width: 340,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.20), color.withOpacity(0.10)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.4), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: -2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: -5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            child: isImageLoading
                ? Container(
                    height: 180,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                      ),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                : (imageUrl != null && imageUrl.isNotEmpty)
                ? Image.network(
                    imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    headers: const {},
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      return Container(
                        height: 180,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withOpacity(0.7)],
                          ),
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('⚠️ Image load failed for $imageUrl: $error');
                      return Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(color: Colors.grey.shade300),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  color.withOpacity(0.3),
                                  BlendMode.overlay,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [color, color.withOpacity(0.7)],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_rounded,
                                    color: Colors.white.withOpacity(0.9),
                                    size: 50,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'صورة الخبر',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : Container(
                    height: 180,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.newspaper_rounded,
                          color: Colors.white.withOpacity(0.7),
                          size: 60,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'لا توجد صورة',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          Container(
            height: 200,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: color.withOpacity(0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 12,
                        color: color.withOpacity(0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.3,
                            height: 1.3,
                          ),
                          softWrap: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.85),
                            height: 1.4,
                          ),
                          softWrap: true,
                        ),
                      ],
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
