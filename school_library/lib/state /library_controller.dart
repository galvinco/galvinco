
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exam_paper.dart';
import '../models/library_pdf.dart';

class OfflinePdfItem {
  final String id;
  final String paperId;
  final String code;
  final String subject;
  final String title; // e.g., 'Question Paper' or 'Marking Guide'
  final String docType; // 'q_paper' or 'marking_guide'
  final String level;
  final int year;
  final String? url;
  final String? sizeLabel;
  final double sizeBytes;

  const OfflinePdfItem({
    required this.id,
    required this.paperId,
    required this.code,
    required this.subject,
    required this.title,
    required this.docType,
    required this.level,
    required this.year,
    this.url,
    this.sizeLabel,
    required this.sizeBytes,
  });
}

class LibraryController extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  int _currentTabIndex = 0;
  final List<int> _tabHistory = [0];

  List<ExamPaper> _cachedPapers = [];
  final Map<String, double> _progressByDocKey = {};
  final List<OfflinePdfItem> _offlineItems = [];

  LibraryPdf _lastOpenedPdf = const LibraryPdf(
    code: 'P425/1',
    title: 'Pure Mathematics',
    subject: 'Mathematics',
    progress: 0.0,
    pdfUrl: 'https://example.com/p425_1.pdf',
  );

  bool _isOnline = true;
  bool _hasShownOfflineNoticeThisVisit = false;

  String _searchQuery = '';
  String _selectedLevel = 'All Levels';
  String _selectedSubject = 'All';
  int? _selectedYear;

  final List<String> levels = const ['All Levels', 'Senior 6', 'Senior 4'];
  final List<String> subjects = const [
    'All',
    'Mathematics',
    'Physics',
    'Entrepreneurship',
    'Chemistry',
  ];
  final List<int> years = const [2026, 2025, 2024, 2023, 2022];

  List<ExamPaper> _allPapers = [];
  bool _isLoadingVault = false;

  int get currentTabIndex => _currentTabIndex;
  bool get canPopTabHistory => _tabHistory.length > 1;
  LibraryPdf get lastOpenedPdf => _lastOpenedPdf;
  bool get isOnline => _isOnline;
  bool get isLoadingVault => _isLoadingVault;
  bool get shouldShowOfflineNotice =>
      !_isOnline && !_hasShownOfflineNoticeThisVisit;

  List<OfflinePdfItem> get offlineItems => List.unmodifiable(_offlineItems);

  double get totalOfflineBytes =>
      _offlineItems.fold(0.0, (sum, item) => sum + item.sizeBytes);

  String get formattedOfflineStorageUsed {
    final bytes = totalOfflineBytes;
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    if (mb < 1) {
      final kb = bytes / 1024;
      return '${kb.toStringAsFixed(0)} KB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  bool isDownloaded({required String paperId, required String docType}) {
    final key = '${paperId}_$docType';
    return _offlineItems.any((item) => item.id == key);
  }

  double _parseSizeToBytes(String? rawSize) {
    if (rawSize == null || rawSize.trim().isEmpty) {
      return 512 * 1024; // default 512 KB when size is not listed
    }
    final normalized = rawSize.trim().toLowerCase();
    final match = RegExp(r'([\d.]+)\s*(gb|mb|kb|b)?').firstMatch(normalized);
    if (match == null) return 512 * 1024;

    final value = double.tryParse(match.group(1) ?? '') ?? 0;
    final unit = match.group(2) ?? 'kb';

    return switch (unit) {
      'gb' => value * 1024 * 1024 * 1024,
      'mb' => value * 1024 * 1024,
      'kb' => value * 1024,
      'b' => value,
      _ => value * 1024,
    };
  }

  void savePaperToOffline({
    required ExamPaper paper,
    required String docType, // 'q_paper' or 'marking_guide'
  }) {
    final isGuide = docType == 'marking_guide';
    final title = isGuide ? 'Marking Guide' : 'Question Paper';
    final url = isGuide ? paper.markingGuideUrl : paper.questionPaperUrl;
    final sizeLabel = isGuide ? paper.markingGuideSize : paper.questionPaperSize;
    final id = '${paper.id}_$docType';

    final existingIndex = _offlineItems.indexWhere((item) => item.id == id);
    final newItem = OfflinePdfItem(
      id: id,
      paperId: paper.id,
      code: paper.code,
      subject: paper.subject.trim().isEmpty ? 'General' : paper.subject.trim(),
      title: title,
      docType: docType,
      level: paper.level,
      year: paper.year,
      url: url,
      sizeLabel: sizeLabel,
      sizeBytes: _parseSizeToBytes(sizeLabel),
    );

    if (existingIndex >= 0) {
      _offlineItems[existingIndex] = newItem;
    } else {
      _offlineItems.add(newItem);
    }
    notifyListeners();
  }

  void removeOfflineItem(String id) {
    _offlineItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  String get searchQuery => _searchQuery;
  String get selectedLevel => _selectedLevel;
  String get selectedSubject => _selectedSubject;
  int? get selectedYear => _selectedYear;

  List<ExamPaper> get filteredPapers {
    final source = _isOnline ? _allPapers : _cachedPapers;
    return source.where(_matchesCurrentFilters).toList();
  }

  bool _matchesCurrentFilters(ExamPaper paper) {
    return paper.matches(
      query: _searchQuery,
      selectedLevel: _selectedLevel,
      selectedSubject: _selectedSubject,
      selectedYear: _selectedYear,
    );
  }

  void selectTab(int index) {
    if (index == _currentTabIndex) {
      if (index == 1) {
        onExamVaultOpened();
      }
      return;
    }

    _currentTabIndex = index;
    if (_tabHistory.last != index) {
      _tabHistory.add(index);
    }

    if (index == 1) {
      onExamVaultOpened();
    } else {
      _hasShownOfflineNoticeThisVisit = false;
    }
    notifyListeners();
  }

  bool handleBackButton() {
    if (_tabHistory.length > 1) {
      _tabHistory.removeLast();
      _currentTabIndex = _tabHistory.last;
      if (_currentTabIndex != 1) {
        _hasShownOfflineNoticeThisVisit = false;
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  void onExamVaultOpened() {
    if (!_isOnline) {
      _hasShownOfflineNoticeThisVisit = true;
    }
    loadVaultPapers(
      subject: _selectedSubject == 'All' ? null : _selectedSubject,
    );
  }

  void markOfflineNoticeShown() {
    _hasShownOfflineNoticeThisVisit = true;
  }

  void setOnlineStatus(bool online) {
    _isOnline = online;
    _hasShownOfflineNoticeThisVisit = false;
    if (_isOnline && _currentTabIndex == 1) {
      loadVaultPapers(
        subject: _selectedSubject == 'All' ? null : _selectedSubject,
      );
    }
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setLevel(String level) {
    _selectedLevel = level;
    notifyListeners();
  }

  void setSubject(String subject) {
    _selectedSubject = subject;
    loadVaultPapers(subject: subject == 'All' ? null : subject);
    notifyListeners();
  }

  void setYear(int? year) {
    _selectedYear = year;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedLevel = 'All Levels';
    _selectedSubject = 'All';
    _selectedYear = null;
    loadVaultPapers();
    notifyListeners();
  }

  void openSubjectInVault(String homeSubject) {
    final mappedSubject = switch (homeSubject.toLowerCase()) {
      'pure math' || 'math' || 'mathematics' => 'Mathematics',
      'physics' => 'Physics',
      'entrepreneurship' => 'Entrepreneurship',
      'chemistry' => 'Chemistry',
      _ => homeSubject,
    };

    _selectedSubject = mappedSubject;
    selectTab(1);
    loadVaultPapers(subject: mappedSubject);
    notifyListeners();
  }

  Future<void> loadVaultPapers({String? subject}) async {
    if (!_isOnline) {
      _isLoadingVault = false;
      notifyListeners();
      return;
    }

    _isLoadingVault = true;
    notifyListeners();

    try {
      final normalizedSubject =
          (subject != null && subject.trim().isNotEmpty && subject != 'All')
              ? subject.trim()
              : null;

      final rows = normalizedSubject != null
          ? await _supabase
                .from('exam_papers')
                .select()
                .ilike('subject', normalizedSubject)
                .order('year', ascending: false)
                .order('code', ascending: true)
          : await _supabase
                .from('exam_papers')
                .select()
                .order('year', ascending: false)
                .order('code', ascending: true);

      final loaded = (rows as List<dynamic>)
          .map(
            (item) =>
                ExamPaper.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();

      _allPapers = loaded;
      if (loaded.isNotEmpty) {
        _cachedPapers = List<ExamPaper>.from(loaded);
      }
    } catch (e, stackTrace) {
      debugPrint('loadVaultPapers ERROR: $e');
      debugPrint('$stackTrace');

      if (_cachedPapers.isNotEmpty && _allPapers.isEmpty) {
        _allPapers = List<ExamPaper>.from(_cachedPapers);
      }
    } finally {
      _isLoadingVault = false;
      notifyListeners();
    }
  }

  void updateReadingProgress({
    required String docKey,
    required int currentPage,
    required int totalPages,
  }) {
    if (totalPages <= 0) return;
    final ratio = (currentPage / totalPages).clamp(0.0, 1.0);
    final previous = _progressByDocKey[docKey] ?? 0.0;
    final nextProgress = ratio > previous ? ratio : previous;

    _progressByDocKey[docKey] = nextProgress;

    if (_lastOpenedPdf.code == docKey || _lastOpenedPdf.title == docKey) {
      _lastOpenedPdf = LibraryPdf(
        code: _lastOpenedPdf.code,
        title: _lastOpenedPdf.title,
        subject: _lastOpenedPdf.subject,
        progress: nextProgress,
        pdfUrl: _lastOpenedPdf.pdfUrl,
        assetPath: _lastOpenedPdf.assetPath,
      );
    }
    notifyListeners();
  }

  void recordOpenedPdf(LibraryPdf pdf) {
    final docKey = pdf.code.isNotEmpty ? pdf.code : pdf.title;
    final savedProgress = (_progressByDocKey[docKey] ?? pdf.progress).clamp(
      0.0,
      1.0,
    );
    _progressByDocKey[docKey] = savedProgress;

    _lastOpenedPdf = LibraryPdf(
      code: pdf.code,
      title: pdf.title,
      subject: pdf.subject,
      progress: savedProgress,
      pdfUrl: pdf.pdfUrl,
      assetPath: pdf.assetPath,
    );
    notifyListeners();
  }
}



