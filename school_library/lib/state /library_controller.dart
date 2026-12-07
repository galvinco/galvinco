/*import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exam_paper.dart';
import '../models/library_pdf.dart';
import 'dart:async';




class LibraryController extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Bottom navigation index & history:
  int _currentTabIndex = 0;
  final List<int> _tabHistory = [0];

  // Cache & dynamic reading progress (replaces fixed 0.6 / 60%)
  List<ExamPaper> _cachedPapers = [];
  final Map<String, double> _progressByDocKey = {};

  LibraryPdf _lastOpenedPdf = LibraryPdf(
    code: 'P425/1',
    title: 'Pure Mathematics',
    subject: 'Mathematics',
    progress: 0.0,
    pdfUrl: 'https://example.com/p425_1.pdf',
  );

  // Connectivity state (flip to test offline mode)
  bool _isOnline = true;
  bool _hasShownOfflineNoticeThisVisit = false;

  // Filter state for Exam Vault
  String _searchQuery = '';
  String _selectedLevel = 'All Levels';
  String _selectedSubject = 'All';
  int? _selectedYear;

  final List<String> levels = ['All Levels', 'Senior 6', 'Senior 4'];
  final List<String> subjects = [
    'All',
    'Mathematics',
    'Physics',
    'Entrepreneurship',
    'Chemistry',
  ];


final List<int> years = const [2026, 2025, 2024, 2023, 2022];




  // Keep your existing `years` list here if already defined in your file
 bool get shouldShowOfflineNotice =>
     !_isOnline && !_hasShownOfflineNoticeThisVisit;

  // Live catalog from Supabase (replaces hardcoded sample papers)
  List<ExamPaper> _allPapers = [];
  bool _isLoadingVault = false;

  int get currentTabIndex => _currentTabIndex;
  bool get canPopTabHistory => _tabHistory.length > 1;
  LibraryPdf get lastOpenedPdf => _lastOpenedPdf;
  bool get isOnline => _isOnline;
  bool get isLoadingVault => _isLoadingVault;

  String get searchQuery => _searchQuery;
  String get selectedLevel => _selectedLevel;
  String get selectedSubject => _selectedSubject;
  int? get selectedYear => _selectedYear;

  List<ExamPaper> get filteredPapers {
    if (!_isOnline) {
      return _cachedPapers.where(_matchesCurrentFilters).toList();
    }
    return _allPapers.where(_matchesCurrentFilters).toList();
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
    loadVaultPapers(subject: _selectedSubject == 'All' ? null : _selectedSubject);
  }

  void markOfflineNoticeShown() {
    _hasShownOfflineNoticeThisVisit = true;
  }

  void setOnlineStatus(bool online) {
    _isOnline = online;
    _hasShownOfflineNoticeThisVisit = false;
    if (_isOnline && _currentTabIndex == 1) {
      loadVaultPapers(subject: _selectedSubject == 'All' ? null : _selectedSubject);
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

  /// Queries `public.exam_papers` from Supabase and caches results for offline fallback.
  Future<void> loadVaultPapers({String? subject}) async {
    if (!_isOnline) {
      _isLoadingVault = false;
      notifyListeners();
      return;
    }

    _isLoadingVault = true;
    notifyListeners();

    try {

debugPrint('loadVaultPapers: online=$_isOnline, querying exam_papers...');


      final rows = await _supabase


      
          .from('exam_papers')
          .select()
          .order('year', ascending: false)
          .order('code', ascending: true);

debugPrint('loadVaultPapers: rows returned = ${(rows as List).length}');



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

  /// Updates reading progress (0.0 to 1.0) based on pages read in a document.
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
    final savedProgress = (_progressByDocKey[docKey] ?? pdf.progress).clamp(0.0, 1.0);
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
// Future.microtask(() => loadVaultPapers());


  
}







/*import 'package:material_ui/material_ui.dart';
import '../models/exam_paper.dart';
import '../models/library_pdf.dart';

class LibraryController extends ChangeNotifier {
  // Bottom navigation index: 0 = Home, 1 = Exam Vault, 2 = Offline Shelf, 3 = Profile
  int _currentTabIndex = 0;
  final List<int> _tabHistory = [0];


/*himport 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exam_paper.dart';

class LibraryController extends ChangeNotifier {
 */ final SupabaseClient _supabase = Supabase.instance.client;

  List<ExamPaper> _papers = [];
  List<ExamPaper> _cachedPapers = [];
  bool _isLoading = false;
  bool _isOfflineMode = false;
  String? _errorMessage;

  List<ExamPaper> get papers => _isOfflineMode ? _cachedPapers : _papers;
  bool get isLoading => _isLoading;
  bool get isOfflineMode => _isOf  final List<int> years = const [2026, 2025, 20
*/
*/


import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exam_paper.dart';
import '../models/library_pdf.dart';

class LibraryController extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Bottom navigation index & history:
  int _currentTabIndex = 0;
  final List<int> _tabHistory = [0];

  // Cache & dynamic reading progress (replaces fixed 0.6 / 60%)
  List<ExamPaper> _cachedPapers = [];
  final Map<String, double> _progressByDocKey = {};

  LibraryPdf _lastOpenedPdf = LibraryPdf(
    code: 'P425/1',
    title: 'Pure Mathematics',
    subject: 'Mathematics',
    progress: 0.0,
    pdfUrl: 'https://example.com/p425_1.pdf',
  );

  // Connectivity state (flip to test offline mode)
  bool _isOnline = true;
  bool _hasShownOfflineNoticeThisVisit = false;

  // Filter state for Exam Vault
  String _searchQuery = '';
  String _selectedLevel = 'All Levels';
  String _selectedSubject = 'All';
  int? _selectedYear;

  final List<String> levels = ['All Levels', 'Senior 6', 'Senior 4'];
  final List<String> subjects = [
    'All',
    'Mathematics',
    'Physics',
    'Entrepreneurship',
    'Chemistry',
  ];

  final List<int> years = const [2026, 2025, 2024, 2023, 2022];

  // Keep your existing `years` list here if already defined in your file
  bool get shouldShowOfflineNotice =>
      !_isOnline && !_hasShownOfflineNoticeThisVisit;

  // Live catalog from Supabase (replaces hardcoded sample papers)
  List<ExamPaper> _allPapers = [];
  bool _isLoadingVault = false;

  int get currentTabIndex => _currentTabIndex;
  bool get canPopTabHistory => _tabHistory.length > 1;
  LibraryPdf get lastOpenedPdf => _lastOpenedPdf;
  bool get isOnline => _isOnline;
  bool get isLoadingVault => _isLoadingVault;

  String get searchQuery => _searchQuery;
  String get selectedLevel => _selectedLevel;
  String get selectedSubject => _selectedSubject;
  int? get selectedYear => _selectedYear;

  List<ExamPaper> get filteredPapers {
    if (!_isOnline) {
      return _cachedPapers.where(_matchesCurrentFilters).toList();
    }
    return _allPapers.where(_matchesCurrentFilters).toList();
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

  /// Queries `public.exam_papers` from Supabase and caches results for offline fallback.
  Future<void> loadVaultPapers({String? subject}) async {
    if (!_isOnline) {
      _isLoadingVault = false;
      notifyListeners();
      return;
    }

    _isLoadingVault = true;
    notifyListeners();

    try {
      debugPrint(
        'loadVaultPapers: online=$_isOnline, querying exam_papers...',
      );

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

      debugPrint('loadVaultPapers: rows returned = ${(rows as List).length}');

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

  /// Updates reading progress (0.0 to 1.0) based on pages read in a document.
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
  // Future.microtask(() => loadVaultPapers());
}

