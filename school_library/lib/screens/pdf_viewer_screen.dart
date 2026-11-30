import 'package:material_ui/material_ui.dart';
import '../models/library_pdf.dart';

class PdfViewerScreen extends StatelessWidget {
  final LibraryPdf document;

  const PdfViewerScreen({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    const navyBg = Color(0xFF121622);
    const cardBg = Color(0xFF1B2132);
    const goldAccent = Color(0xFFD99B26);

    final percent = (document.progress * 100).round();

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
              document.code,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: goldAccent,
              ),
            ),
            Text(
              document.title,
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
            value: document.progress,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation<Color>(goldAccent),
            minHeight: 3,
          ),
          Expanded(
            child: Container(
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
                    '${document.code} — ${document.title}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF121622),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    document.pdfUrl != null
                        ? 'Source: ${document.pdfUrl}'
                        : 'PDF viewer ready — connect database URL to render pages.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
