
import 'package:material_ui/material_ui.dart';
import '../models/library_pdf.dart';
import '../state/library_controller.dart';
import 'pdf_viewer_screen.dart';

class OfflineShelfTab extends StatelessWidget {
  final LibraryController controller;

  const OfflineShelfTab({
    super.key,
    required this.controller,
  });

  static const Color _bgNavy = Color(0xFF121622);
  static const Color _cardNavy = Color(0xFF1A2030);
  static const Color _gold = Color(0xFFD99B26);

  Map<String, List<OfflinePdfItem>> _groupBySubject(List<OfflinePdfItem> items) {
    final Map<String, List<OfflinePdfItem>> grouped = {};
    for (final item in items) {
      final subjectKey =
          item.subject.trim().isEmpty ? 'Other' : item.subject.trim();
      grouped.putIfAbsent(subjectKey, () => []).add(item);
    }
    return grouped;
  }

  void _openPdfReader(BuildContext context, OfflinePdfItem item) {
    final docKey = item.code.isNotEmpty
        ? item.code
        : '${item.subject} — ${item.title}';
    final savedProgress = controller.progressForDoc(docKey, fallback: 0.0);

    final pdfDoc = LibraryPdf(
      code: item.code,
      title: '${item.subject} — ${item.title}',
      subject: item.subject,
      progress: savedProgress,
      pdfUrl: item.url,
      assetPath: item.localPath,
    );
    controller.recordOpenedPdf(pdfDoc);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(
          document: pdfDoc,
          controller: controller,
        ),
      ),
    );
  }

  Future<void> _deleteItem(BuildContext context, OfflinePdfItem item) async {
    await controller.removeOfflineItem(item.id);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text('Removed ${item.code} ${item.title} from Offline Shelf.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showItemMenu(
    BuildContext context,
    TapDownDetails details,
    OfflinePdfItem item,
  ) async {
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      details.globalPosition & const Size(40, 40),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: _cardNavy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
      items: const [
        PopupMenuItem<String>(
          value: 'open',
          child: Row(
            children: [
              Icon(Icons.menu_book_rounded, color: _gold, size: 19),
              SizedBox(width: 10),
              Text(
                'Open to read',
                style: TextStyle(color: Colors.white, fontSize: 13.5),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.redAccent, size: 19),
              SizedBox(width: 10),
              Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent, fontSize: 13.5),
              ),
            ],
          ),
        ),
      ],
    );

    if (!context.mounted || selected == null) return;

    if (selected == 'open') {
      _openPdfReader(context, item);
    } else if (selected == 'delete') {
      await _deleteItem(context, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = controller.offlineItems;
    final grouped = _groupBySubject(items);
    final subjects = grouped.keys.toList();

    return Scaffold(
      backgroundColor: _bgNavy,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Offline Shelf',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _cardNavy,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _gold.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.sd_storage_outlined,
                            color: _gold,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Available offline • Space used: ${controller.formattedOfflineStorageUsed}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${items.length} ${items.length == 1 ? 'file' : 'files'}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 50,
                        color: Colors.white38,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No downloaded PDFs yet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tap Q Paper or Marking Guide in Exam Vault to save PDFs for offline reading.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.builder(
                  itemCount: subjects.length,
                  itemBuilder: (context, sectionIndex) {
                    final subject = subjects[sectionIndex];
                    final subjectItems = grouped[subject]!;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...subjectItems.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GestureDetector(
                                onTapDown: (details) =>
                                    _showItemMenu(context, details, item),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _cardNavy,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${item.code} ${item.title}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.check_circle,
                                                  size: 15,
                                                  color: Colors.greenAccent,
                                                ),
                                                const SizedBox(width: 6),
                                                const Text(
                                                  'Saved',
                                                  style: TextStyle(
                                                    color: Colors.greenAccent,
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                if (item.sizeLabel != null &&
                                                    item.sizeLabel!
                                                        .trim()
                                                        .isNotEmpty) ...[
                                                  Text(
                                                    ' • ${item.sizeLabel}',
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(alpha: 0.65),
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _deleteItem(context, item),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.white70,
                                        ),
                                        tooltip: 'Delete',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}


