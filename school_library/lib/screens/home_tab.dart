import 'package:material_ui/material_ui.dart';        
import '../models/library_pdf.dart';
import '../state/library_controller.dart';
import '../widgets/bottom_anchor_banner.dart';
import 'pdf_viewer_screen.dart';

class HomeTab extends StatelessWidget {
  final LibraryController? controller;
  final void Function(String subject)? onSubjectSelected;

  const HomeTab({
    super.key,
    this.controller,
    this.onSubjectSelected,
  });

  static const Color navyBg = Color(0xFF121622);
  static const Color cardBg = Color(0xFF1A2030);
  static const Color goldAccent = Color(0xFFD99B26);

  static const List<_SubjectTileData> _subjects = [
    _SubjectTileData(
      title: 'Pure Math',
      filterSubject: 'Mathematics',
      icon: Icons.functions,
      tileColor: Color(0xFF2164A8),
    ),
    _SubjectTileData(
      title: 'Physics',
      filterSubject: 'Physics',
      icon: Icons.blur_circular,
      tileColor: Color(0xFFD19318),
    ),
    _SubjectTileData(
      title: 'Entrepreneurship',
      filterSubject: 'Entrepreneurship',
      icon: Icons.business_center_outlined,
      tileColor: Color(0xFF33964A),
    ),
    _SubjectTileData(
      title: 'Chemistry',
      filterSubject: 'Chemistry',
      icon: Icons.science_outlined,
      tileColor: Color(0xFF8C43B8),
    ),
  ];

  void _openPdf(BuildContext context, LibraryPdf pdf) {
    final docKey = pdf.code.isNotEmpty ? pdf.code : pdf.title;
    final savedProgress =
        controller?.progressForDoc(docKey, fallback: pdf.progress) ??
            pdf.progress;
    final docToOpen = LibraryPdf(
      code: pdf.code,
      title: pdf.title,
      subject: pdf.subject,
      progress: savedProgress,
      pdfUrl: pdf.pdfUrl,
      assetPath: pdf.assetPath,
    );

    controller?.recordOpenedPdf(docToOpen);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(
          document: docToOpen,
          controller: controller,
        ),
      ),
    );
  }

  void _handleSubjectTap(BuildContext context, _SubjectTileData item) {
    if (onSubjectSelected != null) {
      onSubjectSelected!(item.filterSubject);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected ${item.title}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activePdf = controller?.lastOpenedPdf;
    final docKey = activePdf == null
        ? ''
        : (activePdf.code.isNotEmpty ? activePdf.code : activePdf.title);
    final liveProgress = activePdf == null
        ? 0.0
        : (controller?.progressForDoc(docKey, fallback: activePdf.progress) ??
            activePdf.progress);

    return Scaffold(
      backgroundColor: navyBg,
      appBar: AppBar(
        backgroundColor: navyBg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Crane Vault",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ContinueRevisingCard(
                      pdf: activePdf,
                      progress: liveProgress,
                      onTap: activePdf == null
                          ? null
                          : () => _openPdf(context, activePdf),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Popular Subjects',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _subjects.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (context, index) {
                        final item = _subjects[index];
                        return _SubjectCard(
                          item: item,
                          onTap: () => _handleSubjectTap(context, item),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const BottomAnchorBanner(
              placement: AnchorBannerPlacement.home,
              backgroundColor: navyBg,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueRevisingCard extends StatelessWidget {
  final LibraryPdf? pdf;
  final double progress;
  final VoidCallback? onTap;

  const _ContinueRevisingCard({
    required this.pdf,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final percentLabel = '${(clampedProgress * 100).round()}%';
    final codeText = pdf?.code ?? '';
    final titleText = pdf?.title ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HomeTab.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Continue Revising',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: HomeTab.navyBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Row(
                children: [
                  const _PdfDocPreview(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          codeText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          titleText,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: clampedProgress,
                                  minHeight: 7,
                                  backgroundColor: Colors.white12,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    HomeTab.goldAccent,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              percentLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _PdfDocPreview extends StatelessWidget {
  const _PdfDocPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 68,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 4, width: 26, color: Colors.black54),
          const SizedBox(height: 6),
          Container(height: 3, width: 38, color: Colors.black26),
          const SizedBox(height: 4),
          Container(height: 3, width: 34, color: Colors.black26),
          const SizedBox(height: 4),
          Container(height: 3, width: 28, color: Colors.black26),
          const Spacer(),
          const Align(
            alignment: Alignment.bottomRight,
            child: Icon(
              Icons.picture_as_pdf,
              size: 14,
              color: HomeTab.goldAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final _SubjectTileData item;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: item.tileColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              item.icon,
              size: 38,
              color: Colors.white,
            ),
            Text(
              item.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectTileData {
  final String title;
  final String filterSubject;
  final IconData icon;
  final Color tileColor;

  const _SubjectTileData({
    required this.title,
    required this.filterSubject,
    required this.icon,
    required this.tileColor,
  });
}



