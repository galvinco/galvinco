import 'package:material_ui/material_ui.dart';
import '../models/library_pdf.dart';
import 'pdf_viewer_screen.dart';

class HomeTab extends StatelessWidget {
  final void Function(String subjectName)? onSubjectSelected;

  const HomeTab({super.key, this.onSubjectSelected});

  // Sample recent PDF — replace with database query later
  static const LibraryPdf _recentPdf = LibraryPdf(
    code: 'P425/1',
    title: 'Pure Mathematics',
    subject: 'Pure Math',
    progress: 0.60,
  );

  void _openPdf(BuildContext context, LibraryPdf pdf) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(document: pdf),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navyBg = Color(0xFF121622);
    const cardBg = Color(0xFF1B2132);
    const goldAccent = Color(0xFFD99B26);

    final subjects = [
      _SubjectItem(
        title: 'Pure Math',
        icon: Icons.functions_rounded,
        color: const Color(0xFF3478B8),
      ),
      _SubjectItem(
        title: 'Physics',
        icon: Icons.blur_circular_rounded,
        color: const Color(0xFFD18E1A),
      ),
      _SubjectItem(
        title: 'Entrepreneurship',
        icon: Icons.business_center_outlined,
        color: const Color(0xFF399E5A),
      ),
      _SubjectItem(
        title: 'Chemistry',
        icon: Icons.science_outlined,
        color: const Color(0xFF8849B8),
      ),
    ];

    return Scaffold(
      backgroundColor: navyBg,
      appBar: AppBar(
        backgroundColor: navyBg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Galvin's Library",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Continue Revising Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Continue Revising',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _openPdf(context, _recentPdf),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: navyBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          children: [
                            // Document Thumbnail Preview
                            Container(
                              width: 54,
                              height: 68,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 5,
                                    width: 26,
                                    color: navyBg,
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    height: 3,
                                    width: 38,
                                    color: Colors.black38,
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 3,
                                    width: 34,
                                    color: Colors.black26,
                                  ),
                                  const SizedBox(height: 3),
                                  Container(
                                    height: 3,
                                    width: 30,
                                    color: Colors.black26,
                                  ),
                                  const Spacer(),
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: Icon(
                                      Icons.picture_as_pdf,
                                      size: 14,
                                      color: goldAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Paper Details & Progress Bar
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _recentPdf.code,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _recentPdf.title,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: _recentPdf.progress,
                                            minHeight: 7,
                                            backgroundColor: Colors.white12,
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(goldAccent),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${(_recentPdf.progress * 100).round()}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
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
              ),

              const SizedBox(height: 24),

              // Popular Subjects Heading
              const Text(
                'Popular Subjects',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),

              // 2x2 Popular Subjects Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: subjects.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.18,
                ),
                itemBuilder: (context, index) {
                  final subject = subjects[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onSubjectSelected?.call(subject.title),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: subject.color,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            subject.icon,
                            size: 38,
                            color: Colors.white,
                          ),
                          Text(
                            subject.title,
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
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectItem {
  final String title;
  final IconData icon;
  final Color color;

  const _SubjectItem({
    required this.title,
    required this.icon,
    required this.color,
  });
}
