import 'dart:io';
import 'package:flutter/material.dart';
import 'package:localsend_app/util/file_manager/fluffy_archive_service.dart';
import 'package:localsend_app/util/file_type_ext.dart';
import 'package:localsend_isolates/util/file_path_helper.dart';

/// Professional, lightweight file & folder visual icon widget for SwiftShere.
/// Supports layered folders, Android green APK badges, archive ZIP/TAR badges,
/// low-RAM image thumbnails, crimson video play badges, and document/audio badges.
class SwiftFileIcon extends StatelessWidget {
  final String name;
  final bool isDirectory;
  final bool selected;
  final String? filePath;
  final double size;

  const SwiftFileIcon({
    required this.name,
    required this.isDirectory,
    this.selected = false,
    this.filePath,
    this.size = 44,
    super.key,
  });

  static bool _isImage(String lower) =>
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.webp') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.bmp') ||
      lower.endsWith('.heic');

  static bool _isVideo(String lower) =>
      lower.endsWith('.mp4') ||
      lower.endsWith('.mkv') ||
      lower.endsWith('.mov') ||
      lower.endsWith('.webm') ||
      lower.endsWith('.avi') ||
      lower.endsWith('.3gp') ||
      lower.endsWith('.m4v');

  static bool _isAudio(String lower) =>
      lower.endsWith('.mp3') ||
      lower.endsWith('.flac') ||
      lower.endsWith('.wav') ||
      lower.endsWith('.m4a') ||
      lower.endsWith('.ogg') ||
      lower.endsWith('.aac');

  static String _archiveTag(String lower) {
    if (lower.endsWith('.zip')) return 'ZIP';
    if (lower.endsWith('.7z')) return '7Z';
    if (lower.endsWith('.rar')) return 'RAR';
    if (lower.endsWith('.jar')) return 'JAR';
    if (lower.endsWith('.tar.gz') || lower.endsWith('.tgz')) return 'TGZ';
    if (lower.endsWith('.tar')) return 'TAR';
    return 'ARC';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(size * 0.26);

    if (selected) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary, cs.primary.withValues(alpha: 0.82)],
          ),
          borderRadius: radius,
        ),
        child: Icon(Icons.check_rounded, size: size * 0.54, color: cs.onPrimary),
      );
    }

    if (isDirectory) {
      return _FolderIconWidget(size: size);
    }

    final lower = name.toLowerCase();

    // Check APK BEFORE archive so .apk always displays the Android green APK badge!
    if (lower.endsWith('.apk') || lower.endsWith('.apks') || lower.endsWith('.xapk')) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFF22C55E), Color(0xFF15803D)],
        icon: Icons.android_rounded,
        tag: 'APK',
      );
    }

    if (FluffyArchiveService.isSupportedArchive(name) || lower.endsWith('.7z') || lower.endsWith('.rar')) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFFF59E0B), Color(0xFFB45309)],
        icon: Icons.folder_zip_rounded,
        tag: _archiveTag(lower),
      );
    }

    if (_isImage(lower)) {
      if (filePath != null && !filePath!.startsWith('content://')) {
        return ClipRRect(
          borderRadius: radius,
          child: Container(
            width: size,
            height: size,
            color: const Color(0xFFE0F2FE),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(filePath!),
                  fit: BoxFit.cover,
                  cacheWidth: 96,
                  filterQuality: FilterQuality.low,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => _ImageFallback(size: size),
                ),
                Positioned(
                  right: 3,
                  bottom: 3,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0284C7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(Icons.photo_rounded, size: size * 0.22, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return _ImageFallback(size: size);
    }

    if (_isVideo(lower)) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFFF43F5E), Color(0xFFBE123C)],
        icon: Icons.play_circle_filled_rounded,
        tag: 'VID',
      );
    }

    if (_isAudio(lower)) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFFA855F7), Color(0xFF7E22CE)],
        icon: Icons.music_note_rounded,
        tag: 'AUD',
      );
    }

    if (lower.endsWith('.pdf')) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFFEF4444), Color(0xFFB91C1C)],
        icon: Icons.picture_as_pdf_rounded,
        tag: 'PDF',
      );
    }

    if (lower.endsWith('.doc') || lower.endsWith('.docx') || lower.endsWith('.odt')) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        icon: Icons.description_rounded,
        tag: 'DOC',
      );
    }

    if (lower.endsWith('.xls') || lower.endsWith('.xlsx') || lower.endsWith('.csv')) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFF10B981), Color(0xFF047857)],
        icon: Icons.table_chart_rounded,
        tag: 'XLS',
      );
    }

    if (lower.endsWith('.txt') || lower.endsWith('.md') || lower.endsWith('.json') || lower.endsWith('.log')) {
      return _TaggedBadge(
        size: size,
        colors: const [Color(0xFF64748B), Color(0xFF334155)],
        icon: Icons.article_rounded,
        tag: 'TXT',
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: radius,
      ),
      child: Icon(name.guessFileType().icon, size: size * 0.50, color: cs.onSurfaceVariant),
    );
  }
}

class _FolderIconWidget extends StatelessWidget {
  final double size;

  const _FolderIconWidget({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Back folder tab
          Positioned(
            top: size * 0.12,
            left: size * 0.08,
            child: Container(
              width: size * 0.42,
              height: size * 0.24,
              decoration: BoxDecoration(
                color: const Color(0xFFD97706),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(size * 0.12),
                  topRight: Radius.circular(size * 0.14),
                ),
              ),
            ),
          ),
          // Back folder upper bar
          Positioned(
            top: size * 0.20,
            left: size * 0.08,
            right: size * 0.08,
            child: Container(
              height: size * 0.22,
              decoration: BoxDecoration(
                color: const Color(0xFFD97706),
                borderRadius: BorderRadius.circular(size * 0.12),
              ),
            ),
          ),
          // Front luminous folder body
          Positioned(
            top: size * 0.26,
            left: size * 0.06,
            right: size * 0.06,
            bottom: size * 0.10,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                ),
                borderRadius: BorderRadius.circular(size * 0.16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 3,
                    offset: Offset(0, 1.5),
                  ),
                ],
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: size * 0.06,
                  margin: EdgeInsets.symmetric(horizontal: size * 0.14, vertical: size * 0.08),
                  decoration: BoxDecoration(
                    color: const Color(0x55FFFFFF),
                    borderRadius: BorderRadius.circular(size * 0.04),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final double size;

  const _ImageFallback({required this.size});

  @override
  Widget build(BuildContext context) {
    return _TaggedBadge(
      size: size,
      colors: const [Color(0xFF38BDF8), Color(0xFF0284C7)],
      icon: Icons.photo_rounded,
      tag: 'IMG',
    );
  }
}

class _TaggedBadge extends StatelessWidget {
  final double size;
  final List<Color> colors;
  final IconData icon;
  final String tag;

  const _TaggedBadge({
    required this.size,
    required this.colors,
    required this.icon,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.26);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: radius,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: size * 0.44, color: Colors.white),
          const SizedBox(height: 1),
          Container(
            padding: EdgeInsets.symmetric(horizontal: size * 0.09, vertical: 0.5),
            decoration: BoxDecoration(
              color: const Color(0x33000000),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: Colors.white,
                fontSize: (size * 0.19).clamp(7.5, 11.0),
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                height: 1.05,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
