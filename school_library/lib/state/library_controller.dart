import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exam_paper.dart';
import '../models/library_pdf.dart';

class OfflinePdfItem {
  final String id;
  final String paperId;
  final String code;
  final String subject;
  final String title;
  final String docType;
  final String level;
  final int year;
  final String? url;
  final String? localPath;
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
    this.localPath,
    this.sizeLabel,
    required this.sizeBytes,
  });

  OfflinePdfItem copyWith({
    String? localPath,
    double? sizeBytes,
  }) {
    return OfflinePdfItem(
      id: id,
      paperId: paperId,
      code: code,
      subject: subject,
      title: title,
      docType: docType,
      level: level,
      year: year,
      url: url,
      localPath: localPath ?? this.localPath,
      sizeLabel: sizeLabel,
      sizeBytes: sizeBytes ?? this.sizeBytes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'paperId': paperId,
        'code': code,
        'subject': subject,
        'title': title,
        'docType': docType,
        'level': level,
        'year': year,
        'url': url,
        'localPath': localPath,
        'sizeLabel': sizeLabel,
        'sizeBytes': sizeBytes,
      };

  factory OfflinePdfItem.fromJson(Map<String, dynamic> json) {
    final rawSize = json['sizeBytes'];
    final parsedBytes = rawSize is num
        ? rawSize.toDouble()
        : double.tryParse(rawSize?.toString() ?? '') ?? 0.0;

    return OfflinePdfItem(
      id: (json['id'] ?? '').toString(),
      paperId: (json['paperId'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      subject: (json['subject'] ?? 'General').toString(),
      title: (json['title'] ?? '').toString(),
      docType: (json['docType'] ?? 'q_paper').toString(),
      level: (json['level'] ?? '').toString(),
      year: json['year'] is int
          ? json['year'] as int
          : int.tryParse(json['year']?.toString() ?? '') ?? 0,
      url: json['url']?.toString(),
      localPath: json['localPath']?.toString(),
      sizeLabel: json['sizeLabel']?.toString(),
      sizeBytes: parsedBytes,
    );
  }
}

class LibraryController extends ChangeNotifier {
  static const String _offlineStorageKey = 'crane_vault_offline_items_v1';
  static const String _lastOpenedPdfKey = 'crane_vault_last_opened_pdf_v1';
  static const String _progressMapKey = 'crane_vault_progress_map_v1';

  SupabaseClient? _supabaseOverride;
  SupabaseClient get _supabase {
    final override = _supabaseOverride;
    if (override != null) return override;
    return Supabase.instance.client;
  }

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isDisposed = false;
  int _vaultRequestToken = 0;

  int _currentTabIndex = 0;
  final List<int> _tabHistory = [0];

  List<ExamPaper> _cachedPapers = [];
  final Map<String, double> _progressByDocKey = {};
  final List<OfflinePdfItem> _offlineItems = [];

  LibraryPdf? _lastOpenedPdf;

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

  LibraryController({SupabaseClient? supabaseClient}) {
    _supabaseOverride = supabaseClient;
    unawaited(_initControllerSafe());
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> _initControllerSafe() async {
    try {
      await _loadPersistedOfflineItems();
      await _loadPersistedReadingState();
      if (_isDisposed) return;
      await refreshConnectivityStatus();
      if (_isDisposed) return;
      _connectivitySub = _connectivity.onConnectivityChanged.listen(
        (results) {
          if (_isDisposed) return;
          unawaited(_applyConnectivityResults(results));
        },
        onError: (Object error, StackTrace stack) {
          debugPrint('Connectivity stream ERROR: $error');
        },
      );
    } catch (e, stack) {
      debugPrint('_initControllerSafe ERROR: $e\n$stack');
    }
  }

  Future<void> refreshConnectivityStatus() async {
    if (_isDisposed) return;
    try {
      final results = await _connectivity.checkConnectivity();
      if (_isDisposed) return;
      await _applyConnectivityResults(results);
    } catch (_) {
      // Keep current state if check fails
    }
  }

  Future<void> _applyConnectivityResults(
    List<ConnectivityResult> results,
  ) async {
    if (_isDisposed) return;
    final hasInterface = results.any((r) => r != ConnectivityResult.none);
    bool reachable = false;
    if (hasInterface) {
      if (kIsWeb) {
        reachable = true;
      } else {
        try {
          final lookup = await InternetAddress.lookup('example.com')
              .timeout(const Duration(seconds: 3));
          reachable =
              lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
        } catch (_) {
          reachable = false;
        }
      }
    }

    if (_isDisposed) return;
    final previous = _isOnline;
    _isOnline = reachable;
    if (previous != _isOnline) {
      _hasShownOfflineNoticeThisVisit = false;
      if (_isOnline && _currentTabIndex == 1) {
        unawaited(
          loadVaultPapers(
            subject: _selectedSubject == 'All' ? null : _selectedSubject,
          ),
        );
      }
      _safeNotify();
    }
  }

  Future<void> _loadPersistedOfflineItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_offlineStorageKey);
      if (raw == null || raw.isEmpty || _isDisposed) return;

      final decoded = jsonDecode(raw) as List<dynamic>;
      final restored = <OfflinePdfItem>[];

      for (final entry in decoded) {
        final item =
            OfflinePdfItem.fromJson(Map<String, dynamic>.from(entry as Map));
        if (!kIsWeb && item.localPath != null && item.localPath!.isNotEmpty) {
          final file = File(item.localPath!);
          if (await file.exists()) {
            final len = await file.length();
            restored.add(
              item.copyWith(
                sizeBytes: len > 0 ? len.toDouble() : item.sizeBytes,
              ),
            );
          }
        } else {
          restored.add(item);
        }
      }

      if (_isDisposed) return;
      _offlineItems
        ..clear()
        ..addAll(restored);
      _safeNotify();
    } catch (e) {
      debugPrint('_loadPersistedOfflineItems ERROR: $e');
    }
  }

  Future<void> _persistOfflineItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _offlineItems.map((e) => e.toJson()).toList(),
      );
      await prefs.setString(_offlineStorageKey, encoded);
    } catch (e) {
      debugPrint('_persistOfflineItems ERROR: $e');
    }
  }

  Future<void> _loadPersistedReadingState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_isDisposed) return;

      final rawMap = prefs.getString(_progressMapKey);
      if (rawMap != null && rawMap.isNotEmpty) {
        final decodedMap = jsonDecode(rawMap) as Map<String, dynamic>;
        _progressByDocKey.clear();
        decodedMap.forEach((key, value) {
          final parsed = value is num
              ? value.toDouble()
              : double.tryParse(value?.toString() ?? '') ?? 0.0;
          _progressByDocKey[key] = parsed.clamp(0.0, 1.0);
        });
      }

      final rawLast = prefs.getString(_lastOpenedPdfKey);
      if (rawLast != null && rawLast.isNotEmpty) {
        final decodedLast = jsonDecode(rawLast) as Map<String, dynamic>;
        final code = (decodedLast['code'] ?? '').toString();
        final title = (decodedLast['title'] ?? '').toString();
        final subject = (decodedLast['subject'] ?? '').toString();
        final docKey = code.isNotEmpty ? code : title;
        final savedProgress =
            (_progressByDocKey[docKey] ?? decodedLast['progress'] ?? 0.0);
        final progressDouble = savedProgress is num
            ? savedProgress.toDouble()
            : double.tryParse(savedProgress.toString()) ?? 0.0;

        String? assetPath = decodedLast['assetPath']?.toString();
        if (!kIsWeb && (assetPath == null || assetPath.isEmpty)) {
          final matchingItem = _offlineItems.cast<OfflinePdfItem?>().firstWhere(
                (item) =>
                    item != null &&
                    ((code.isNotEmpty && item.code == code) ||
                        '${item.subject} — ${item.title}' == title) &&
                    item.localPath != null &&
                    item.localPath!.isNotEmpty,
                orElse: () => null,
              );
          assetPath = matchingItem?.localPath;
        }

        if (code.isNotEmpty || title.isNotEmpty) {
          _lastOpenedPdf = LibraryPdf(
            code: code,
            title: title,
            subject: subject,
            progress: progressDouble.clamp(0.0, 1.0),
            pdfUrl: decodedLast['pdfUrl']?.toString(),
            assetPath: assetPath,
          );
        }
      }

      _safeNotify();
    } catch (e) {
      debugPrint('_loadPersistedReadingState ERROR: $e');
    }
  }

  Future<void> _persistReadingState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_progressMapKey, jsonEncode(_progressByDocKey));
      final currentLast = _lastOpenedPdf;
      if (currentLast != null) {
        await prefs.setString(
          _lastOpenedPdfKey,
          jsonEncode({
            'code': currentLast.code,
            'title': currentLast.title,
            'subject': currentLast.subject,
            'progress': currentLast.progress,
            'pdfUrl': currentLast.pdfUrl,
            'assetPath': currentLast.assetPath,
          }),
        );
      }
    } catch (e) {
      debugPrint('_persistReadingState ERROR: $e');
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _connectivitySub?.cancel();
    super.dispose();
  }

  int get currentTabIndex => _currentTabIndex;
  bool get canPopTabHistory => _tabHistory.length > 1;
  LibraryPdf? get lastOpenedPdf => _lastOpenedPdf;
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

  double progressForDoc(String docKey, {double fallback = 0.0}) {
    return (_progressByDocKey[docKey] ?? fallback).clamp(0.0, 1.0);
  }

  bool isDownloaded({required String paperId, required String docType}) {
    final key = '${paperId}_$docType';
    return _offlineItems.any((item) => item.id == key);
  }

  double _parseSizeToBytes(String? rawSize) {
    if (rawSize == null || rawSize.trim().isEmpty) {
      return 512 * 1024;
    }
    final normalized = rawSize.trim().toLowerCase();
    final match =
        RegExp(r'([\d.]+)\s*(gb|mb|kb|b)?').firstMatch(normalized);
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

  Future<bool> savePaperToOffline({
    required ExamPaper paper,
    required String docType,
  }) async {
    final isGuide = docType == 'marking_guide';
    final title = isGuide ? 'Marking Guide' : 'Question Paper';
    final url = isGuide ? paper.markingGuideUrl : paper.questionPaperUrl;
    final sizeLabel = isGuide ? paper.markingGuideSize : paper.questionPaperSize;
    final id = '${paper.id}_$docType';

    String? savedFilePath;
    double actualBytes = _parseSizeToBytes(sizeLabel);

    if (!kIsWeb && url != null && url.trim().isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(url.trim()));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          final dir = await getApplicationDocumentsDirectory();
          final shelfDir = Directory('${dir.path}/offline_shelf');
          if (!await shelfDir.exists()) {
            await shelfDir.create(recursive: true);
          }
          final safeName = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
          final file = File('${shelfDir.path}/$safeName.pdf');
          await file.writeAsBytes(response.bodyBytes, flush: true);
          savedFilePath = file.path;
          actualBytes = response.bodyBytes.length.toDouble();
        }
      } catch (e) {
        debugPrint('PDF download error ($id): $e');
      }
    }

    if (_isDisposed) return false;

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
      localPath: savedFilePath,
      sizeLabel: sizeLabel,
      sizeBytes: actualBytes,
    );

    if (existingIndex >= 0) {
      _offlineItems[existingIndex] = newItem;
    } else {
      _offlineItems.add(newItem);
    }

    await _persistOfflineItems();
    _safeNotify();
    return true;
  }

  Future<void> removeOfflineItem(String id) async {
    final index = _offlineItems.indexWhere((item) => item.id == id);
    if (index >= 0) {
      final target = _offlineItems[index];
      if (!kIsWeb && target.localPath != null && target.localPath!.isNotEmpty) {
        try {
          final file = File(target.localPath!);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (_) {}
      }
      _offlineItems.removeAt(index);
      await _persistOfflineItems();
      _safeNotify();
    }
  }

  Future<void> clearReadingProgress() async {
    _progressByDocKey.clear();
    _lastOpenedPdf = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_progressMapKey);
      await prefs.remove(_lastOpenedPdfKey);
    } catch (e) {
      debugPrint('clearReadingProgress ERROR: $e');
    }
    _safeNotify();
  }

  Future<void> clearOfflineCache() async {
    final snapshot = List<OfflinePdfItem>.of(_offlineItems);
    if (!kIsWeb) {
      for (final item in snapshot) {
        if (item.localPath != null && item.localPath!.isNotEmpty) {
          try {
            final file = File(item.localPath!);
            if (await file.exists()) {
              await file.delete();
            }
          } catch (_) {}
        }
      }
    }
    _offlineItems.clear();
    await _persistOfflineItems();
    _safeNotify();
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
    _safeNotify();
  }

  bool handleBackButton() {
    if (_tabHistory.length > 1) {
      _tabHistory.removeLast();
      _currentTabIndex = _tabHistory.last;
      if (_currentTabIndex != 1) {
        _hasShownOfflineNoticeThisVisit = false;
      }
      _safeNotify();
      return true;
    }
    return false;
  }

  void onExamVaultOpened() {
    unawaited(refreshConnectivityStatus());
    if (!_isOnline) {
      _hasShownOfflineNoticeThisVisit = true;
    }
    unawaited(
      loadVaultPapers(
        subject: _selectedSubject == 'All' ? null : _selectedSubject,
      ),
    );
  }

  void markOfflineNoticeShown() {
    _hasShownOfflineNoticeThisVisit = true;
  }

  void setOnlineStatus(bool online) {
    _isOnline = online;
    _hasShownOfflineNoticeThisVisit = false;
    if (_isOnline && _currentTabIndex == 1) {
      unawaited(
        loadVaultPapers(
          subject: _selectedSubject == 'All' ? null : _selectedSubject,
        ),
      );
    }
    _safeNotify();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    _safeNotify();
  }

  void setLevel(String level) {
    _selectedLevel = level;
    _safeNotify();
  }

  void setSubject(String subject) {
    _selectedSubject = subject;
    unawaited(loadVaultPapers(subject: subject == 'All' ? null : subject));
    _safeNotify();
  }

  void setYear(int? year) {
    _selectedYear = year;
    _safeNotify();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedLevel = 'All Levels';
    _selectedSubject = 'All';
    _selectedYear = null;
    unawaited(loadVaultPapers());
    _safeNotify();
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
    _safeNotify();
  }

  Future<void> loadVaultPapers({String? subject}) async {
    if (_isDisposed) return;
    if (!_isOnline) {
      _isLoadingVault = false;
      _safeNotify();
      return;
    }

    final requestToken = ++_vaultRequestToken;
    _isLoadingVault = true;
    _safeNotify();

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

      if (_isDisposed || requestToken != _vaultRequestToken) return;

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
      if (_isDisposed || requestToken != _vaultRequestToken) return;
      debugPrint('loadVaultPapers ERROR: $e');
      debugPrint('$stackTrace');

      if (_cachedPapers.isNotEmpty && _allPapers.isEmpty) {
        _allPapers = List<ExamPaper>.from(_cachedPapers);
      }
    } finally {
      if (requestToken == _vaultRequestToken) {
        _isLoadingVault = false;
        _safeNotify();
      }
    }
  }

  void updateReadingProgress({
    required String docKey,
    required int currentPage,
    required int totalPages,
  }) {
    if (totalPages <= 0) return;
    final clampedPage = currentPage.clamp(1, totalPages);
    final ratio = (clampedPage / totalPages).clamp(0.0, 1.0);
    final previous = _progressByDocKey[docKey] ?? 0.0;
    final nextProgress = ratio > previous ? ratio : previous;

    _progressByDocKey[docKey] = nextProgress;

    final currentLast = _lastOpenedPdf;
    if (currentLast != null &&
        (currentLast.code == docKey || currentLast.title == docKey)) {
      _lastOpenedPdf = LibraryPdf(
        code: currentLast.code,
        title: currentLast.title,
        subject: currentLast.subject,
        progress: nextProgress,
        pdfUrl: currentLast.pdfUrl,
        assetPath: currentLast.assetPath,
      );
    }
    unawaited(_persistReadingState());
    _safeNotify();
  }

  void recordOpenedPdf(LibraryPdf pdf) {
    final docKey = pdf.code.isNotEmpty ? pdf.code : pdf.title;
    final savedProgress = (_progressByDocKey[docKey] ?? pdf.progress).clamp(
      0.0,
      1.0,
    );
    _progressByDocKey[docKey] = savedProgress;

    String? resolvedAssetPath = pdf.assetPath;
    if (!kIsWeb && (resolvedAssetPath == null || resolvedAssetPath.isEmpty)) {
      final matchingItem = _offlineItems.cast<OfflinePdfItem?>().firstWhere(
            (item) =>
                item != null &&
                (item.code == pdf.code ||
                    '${item.subject} — ${item.title}' == pdf.title) &&
                item.localPath != null &&
                item.localPath!.isNotEmpty,
            orElse: () => null,
          );
      resolvedAssetPath = matchingItem?.localPath;
    }

    _lastOpenedPdf = LibraryPdf(
      code: pdf.code,
      title: pdf.title,
      subject: pdf.subject,
      progress: savedProgress,
      pdfUrl: pdf.pdfUrl,
      assetPath: resolvedAssetPath,
    );
    unawaited(_persistReadingState());
    _safeNotify();
  }
}
