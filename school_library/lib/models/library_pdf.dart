class LibraryPdf {
  final String code;
  final String title;
  final String subject;
  final double progress; // 0.0 to 1.0
  final String? pdfUrl; // Ready for database URLs later
  final String? assetPath; // Optional local asset fallback

  const LibraryPdf({
    required this.code,
    required this.title,
    required this.subject,
    this.progress = 0.0,
    this.pdfUrl,
    this.assetPath,
  });
}
