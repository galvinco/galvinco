class ExamPaper {


   final String id;
  final String code;
  final String subject;
  final String topics;
  final String level; // e.g., 'Senior 6', 'Senior 4'
  final int year; // e.g., 2026, 2025, 2024
  final String tag; // e.g., '12sp', '1psx'
  final String? questionPaperUrl;
  final String? questionPaperSize;
  final String? markingGuideUrl;
  final String? markingGuideSize;

  // Pre-normalized strings for instant filtering
  final String _searchBlob;
  final String _normalizedSubject;
  final String _normalizedLevel;

  ExamPaper({
    required this.id,
    required this.code,
    required this.subject,
    required this.topics,
    required this.level,
    required this.year,
    required this.tag,
    this.questionPaperUrl,
    this.questionPaperSize,
    this.markingGuideUrl,
    this.markingGuideSize,
  })  : _searchBlob =
            '$code $subject $topics $level $year $tag'.toLowerCase(),
        _normalizedSubject = subject.toLowerCase(),
        _normalizedLevel = level.toLowerCase();

  factory ExamPaper.fromJson(Map<String, dynamic> json) {
    String? cleanNullable(dynamic value) {
      if (value == null) return null;
      final str = value.toString().trim();
      return str.isEmpty ? null : str;
    }

    final rawYear = json['year'];
    final int parsedYear = rawYear is int
        ? rawYear
        : int.tryParse(rawYear?.toString() ?? '') ?? 0;

    return ExamPaper(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
     // title: (json['title'] ?? '').toString(),
      level: (json['level'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      year: parsedYear,
      topics: (json['topics'] ?? '').toString(),
      tag: (json['tag'] ?? '').toString(),
      questionPaperUrl: cleanNullable(json['q_paper_url']),
      questionPaperSize: cleanNullable(json['q_paper_size']),
      markingGuideUrl: cleanNullable(json['marking_guide_url']),
      markingGuideSize: cleanNullable(json['marking_guide_size']),
    );
  }



  bool get hasQuestionPaper =>
      questionPaperUrl != null && questionPaperUrl!.trim().isNotEmpty;

  bool get hasMarkingGuide =>
      markingGuideUrl != null && markingGuideUrl!.trim().isNotEmpty;

  bool matches({
    required String query,
    required String selectedLevel,
    required String selectedSubject,
    required int? selectedYear,
  }) {
    if (selectedLevel != 'All Levels' &&
        _normalizedLevel != selectedLevel.toLowerCase()) {
      return false;
    }

    if (selectedSubject != 'All' &&
        _normalizedSubject != selectedSubject.toLowerCase()) {
      return false;
    }

    if (selectedYear != null && year != selectedYear) {
      return false;
    }

    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return true;

    final tokens = trimmed.split(RegExp(r'\s+'));
    for (final token in tokens) {
      if (!_searchBlob.contains(token)) return false;
    }
    return true;
  }
}
