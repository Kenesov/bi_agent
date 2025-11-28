import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/app_theme.dart';
import '../../../core/api/api_constants.dart';

class FileAttachment extends StatefulWidget {
  final FileInfo file;

  const FileAttachment({
    super.key,
    required this.file,
  });

  @override
  State<FileAttachment> createState() => _FileAttachmentState();
}

class _FileAttachmentState extends State<FileAttachment> {
  bool _isDownloading = false;
  double _downloadProgress = 0;
  String? _localFilePath;

  String get _fullUrl => widget.file.url.startsWith('http')
      ? widget.file.url
      : '${ApiConstants.baseUrl}${widget.file.url}';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // If it's an image/chart, show preview
    if (widget.file.isImage || widget.file.isChart) {
      return _buildImagePreview(context, isDark);
    }

    // Otherwise show file card (PDF, CSV, etc.)
    return _buildFileCard(context, isDark);
  }

  Widget _buildImagePreview(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () => _showFullImage(context, _fullUrl),
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 280,
          maxHeight: 200,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: CachedNetworkImage(
            imageUrl: _fullUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileCard(BuildContext context, bool isDark) {
    final fileType = _getFileType();

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // File Icon & Info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // File Type Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: fileType.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    fileType.icon,
                    color: fileType.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                // File Name & Type
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.file.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fileType.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Download Progress
          if (_isDownloading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: _downloadProgress,
                    backgroundColor: isDark
                        ? AppColors.borderDark
                        : const Color(0xFFE5E7EB),
                    valueColor: AlwaysStoppedAnimation<Color>(fileType.color),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(_downloadProgress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                  ),
                ],
              ),
            ),

          const Divider(height: 1),

          // Action Buttons
          Row(
            children: [
              // Open / Preview Button
              Expanded(
                child: InkWell(
                  onTap: _isDownloading ? null : () => _openFile(context),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(11),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 18,
                          color: _isDownloading
                              ? Colors.grey
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Ochish',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _isDownloading
                                ? Colors.grey
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: isDark ? AppColors.borderDark : const Color(0xFFE5E7EB),
              ),

              // Download Button
              Expanded(
                child: InkWell(
                  onTap: _isDownloading ? null : () => _downloadFile(context),
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(11),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isDownloading
                              ? Icons.hourglass_top
                              : Icons.download_outlined,
                          size: 18,
                          color: _isDownloading
                              ? Colors.grey
                              : AppColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isDownloading ? 'Yuklanmoqda' : 'Yuklash',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _isDownloading
                                ? Colors.grey
                                : AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _FileTypeInfo _getFileType() {
    if (widget.file.isPdf) {
      return _FileTypeInfo(
        icon: Icons.picture_as_pdf_rounded,
        color: const Color(0xFFEA4335),
        label: 'PDF Document',
      );
    } else if (widget.file.isCsv) {
      return _FileTypeInfo(
        icon: Icons.table_chart_rounded,
        color: const Color(0xFF34A853),
        label: 'CSV Spreadsheet',
      );
    } else if (widget.file.type.toLowerCase().contains('excel') ||
        widget.file.name.toLowerCase().endsWith('.xlsx') ||
        widget.file.name.toLowerCase().endsWith('.xls')) {
      return _FileTypeInfo(
        icon: Icons.grid_on_rounded,
        color: const Color(0xFF34A853),
        label: 'Excel Spreadsheet',
      );
    } else if (widget.file.isImage) {
      return _FileTypeInfo(
        icon: Icons.image_rounded,
        color: const Color(0xFF4285F4),
        label: 'Image',
      );
    } else {
      return _FileTypeInfo(
        icon: Icons.insert_drive_file_rounded,
        color: const Color(0xFF5F6368),
        label: 'File',
      );
    }
  }

  Future<void> _openFile(BuildContext context) async {
    // Agar allaqachon yuklangan bo'lsa, local dan ochish
    if (_localFilePath != null && await File(_localFilePath!).exists()) {
      await OpenFile.open(_localFilePath!);
      return;
    }

    // Yuklab keyin ochish
    await _downloadAndOpen(context);
  }

  Future<void> _downloadAndOpen(BuildContext context) async {
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0;
    });

    try {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/${widget.file.name}';

      final dio = Dio();
      await dio.download(
        _fullUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() {
        _localFilePath = filePath;
        _isDownloading = false;
      });

      // Faylni ochish
      await OpenFile.open(filePath);
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Faylni ochishda xatolik: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _downloadFile(BuildContext context) async {
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0;
    });

    try {
      // Downloads papkasiga saqlash
      Directory? downloadDir;

      if (Platform.isAndroid) {
        downloadDir = Directory('/storage/emulated/0/Download');
        if (!await downloadDir.exists()) {
          downloadDir = await getExternalStorageDirectory();
        }
      } else {
        downloadDir = await getApplicationDocumentsDirectory();
      }

      final filePath = '${downloadDir!.path}/${widget.file.name}';

      final dio = Dio();
      await dio.download(
        _fullUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() {
        _localFilePath = filePath;
        _isDownloading = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('${widget.file.name} yuklandi'),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.success,
            action: SnackBarAction(
              label: 'Ochish',
              textColor: Colors.white,
              onPressed: () => OpenFile.open(filePath),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yuklashda xatolik: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showFullImage(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullImageViewer(url: url, fileName: widget.file.name),
      ),
    );
  }
}

class _FileTypeInfo {
  final IconData icon;
  final Color color;
  final String label;

  _FileTypeInfo({
    required this.icon,
    required this.color,
    required this.label,
  });
}

class _FullImageViewer extends StatelessWidget {
  final String url;
  final String fileName;

  const _FullImageViewer({
    required this.url,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(fileName),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
      body: InteractiveViewer(
        child: Center(
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            placeholder: (context, url) => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            errorWidget: (context, url, error) => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.white, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Failed to load image',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}