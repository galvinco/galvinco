import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf_viewer_plus/pdf_viewer_plus.dart';
import '../models/library_pdf.dart';
import '../state/library_controller.dart';

class PdfViewerScreen extends StatefulWidget {
  final LibraryPdf document;
  final LibraryController? controller;

  const PdfViewerScreen({
    super.key,
    required this.document,
    this.controller,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  Uint8List? _localBytes;
  bool _loadingLocal = false;
  String? _loadError;
  late double _currentProgress;

  String get _docKey => widget.document.code.isNotEmpty
      ? widget.document.code
      : widget.document.title;

  @override
  void initState() {
    super.initState();
    _currentProgress = widget.controller
            ?.progressForDoc(_docKey, fallback: widget.document.progress) ??
        widget.document.progress.clamp(0.0, 1.0);
    _loadLocalPdfIfAvailable();
  }

  Future<void> _loadLocalPdfIfAvailable() async {
    final localPath = widget.document.assetPath;
    if (!kIsWeb && localPath != null && localPath.trim().isNotEmpty) {
      setState(() {
        _loadingLocal = true;
        _loadError = null;
      });
      try {
        final file = File(localPath.trim());
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (mounted) {
            setState(() {
              _localBytes = bytes;
              _loadingLocal = false;
            });
          }
          return;
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _loadError = 'Could not read saved PDF file: $e';
            _loadingLocal = false;
          });
        }
        return;
      }
    }
    if (mounted) {
      setState(() => _loadingLocal = false);
    }
  }

  void _recordRatio(double ratio) {
    final clamped = ratio.clamp(0.0, 1.0);
    final nextProgress = clamped > _currentProgress ? clamped : _currentProgress;
    if (nextProgress != _currentProgress && mounted) {
      setState(() {
        _currentProgress = nextProgress;
      });
    }
    widget.controller?.updateReadingProgress(
      docKey: _docKey,
      currentPage: (nextProgress * 100).round().clamp(1, 100),
      totalPages: 100,
    );
  }

  Widget _buildScrollTrackedViewer(Widget viewer) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final maxExtent = notification.metrics.maxScrollExtent;
        if (maxExtent > 0) {
          final scrollRatio =
              (notification.metrics.pixels / maxExtent).clamp(0.0, 1.0);
          _recordRatio(scrollRatio);
        }
        return false;
      },
      child: viewer,
    );
  }

  Widget _buildViewerBody() {
    if (_loadingLocal) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFD99B26)),
      );
    }

    if (_localBytes != null && _localBytes!.isNotEmpty) {
      return _buildScrollTrackedViewer(
        PdfViewer(
          pdfData: _localBytes,
          errorBuilder: (context, error) => _buildFallbackView(
            'Unable to render PDF pages: $error',
          ),
        ),
      );
    }

    final url = widget.document.pdfUrl;
    if (url != null && url.trim().isNotEmpty) {
      return _buildScrollTrackedViewer(
        PdfViewer(
          pdfPath: url.trim(),
          errorBuilder: (context, error) => _buildFallbackView(
            'Unable to load PDF: $error',
          ),
        ),
      );
    }

    return _buildFallbackView('No PDF file or URL available for this document.');
  }

  Widget _buildFallbackView(String message) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.picture_as_pdf_rounded,
            size: 64,
            color: Color(0xFF121622),
          ),
          const SizedBox(height: 16),
          Text(
            '${widget.document.code} — ${widget.document.title}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF121622),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navyBg = Color(0xFF121622);
    const cardBg = Color(0xFF1B2132);
    const goldAccent = Color(0xFFD99B26);

    final clampedProgress = _currentProgress.clamp(0.0, 1.0);
    final percent = (clampedProgress * 100).round();

    return Scaffold(
      backgroundColor: navyBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.document.code,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: goldAccent,
              ),
            ),
            Text(
              widget.document.title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '$percent%',
                style: const TextStyle(
                  color: goldAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: clampedProgress,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation<Color>(goldAccent),
            minHeight: 3,
          ),
          if (_loadError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(
                _loadError!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
          Expanded(child: _buildViewerBody()),
        ],
      ),
    );
  }
}




