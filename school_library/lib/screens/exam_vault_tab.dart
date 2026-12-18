import 'package:material_ui/material_ui.dart';
import '../models/exam_paper.dart';
import '../state/library_controller.dart';
import '../widgets/bottom_anchor_banner.dart';

class ExamVaultTab extends StatefulWidget {
  final LibraryController controller;

  const ExamVaultTab({
    super.key,
    required this.controller,
  });

  @override
  State<ExamVaultTab> createState() => _ExamVaultTabState();
}

class _ExamVaultTabState extends State<ExamVaultTab> {
  static const Color _bgNavy = Color(0xFF121622);
  static const Color _cardNavy = Color(0xFF1A2030);
  static const Color _gold = Color(0xFFD99B26);
  static const List<int> _filterYears = [2026, 2027, 2028, 2029, 2030];

  late final TextEditingController _searchController;
  bool _initialLoadScheduled = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
    widget.controller.addListener(_onControllerUpdate);
    _scheduleInitialLoadOnce();
  }

  void _scheduleInitialLoadOnce() {
    if (_initialLoadScheduled) return;
    _initialLoadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.controller.onExamVaultOpened();
      _checkOfflineNotification();
    });
  }

  @override
  void didUpdateWidget(covariant ExamVaultTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerUpdate);
      widget.controller.addListener(_onControllerUpdate);
      _initialLoadScheduled = false;
      _scheduleInitialLoadOnce();
    }
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.text = widget.controller.searchQuery;
    }
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.text = widget.controller.searchQuery;
    }
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkOfflineNotification();
    });
  }

  void _checkOfflineNotification() {
    if (!mounted) return;
    if (widget.controller.shouldShowOfflineNotice) {
      widget.controller.markOfflineNoticeShown();
      _showNotice(
        'No internet connection — showing no files from the database.',
      );
    }
  }

  void _showNotice(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleQuestionPaper(ExamPaper paper) async {
    if (!paper.hasQuestionPaper) {
      _showNotice('Question paper for ${paper.code} is not available yet.');
      return;
    }
    _showNotice('Downloading ${paper.code} Question Paper...');
    await widget.controller.savePaperToOffline(
      paper: paper,
      docType: 'q_paper',
    );
    if (!mounted) return;
    _showNotice('Saved ${paper.code} Question Paper to Offline Shelf.');
  }

  Future<void> _handleMarkingGuide(ExamPaper paper) async {
    if (!paper.hasMarkingGuide) {
      _showNotice('Marking guide for ${paper.code} is not there.');
      return;
    }
    _showNotice('Downloading ${paper.code} Marking Guide...');
    await widget.controller.savePaperToOffline(
      paper: paper,
      docType: 'marking_guide',
    );
    if (!mounted) return;
    _showNotice('Saved ${paper.code} Marking Guide to Offline Shelf.');
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final papers = ctrl.filteredPapers;

    return Scaffold(
      backgroundColor: _bgNavy,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Exam Vault',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    ctrl.refreshConnectivityStatus(),
                                icon: Icon(
                                  ctrl.isOnline ? Icons.wifi : Icons.wifi_off,
                                  size: 18,
                                  color:
                                      ctrl.isOnline ? _gold : Colors.redAccent,
                                ),
                                label: Text(
                                  ctrl.isOnline ? 'Online' : 'Offline',
                                  style: TextStyle(
                                    color:
                                        ctrl.isOnline ? _gold : Colors.redAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _searchController,
                            onChanged: ctrl.setSearchQuery,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText:
                                  'Search paper code or topic (e.g., P510/2, Calculus...)',
                              hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha: 0.55),
                                fontSize: 13,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.white70,
                              ),
                              suffixIcon: ctrl.searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: Colors.white70,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        ctrl.setSearchQuery('');
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: _cardNavy,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildChipRow(
                            items: ctrl.levels,
                            isSelected: (item) => ctrl.selectedLevel == item,
                            labelFor: (item) => item,
                            onTap: (item) => ctrl.setLevel(item),
                          ),
                          const SizedBox(height: 8),
                          _buildChipRow(
                            items: ctrl.subjects,
                            isSelected: (item) => ctrl.selectedSubject == item,
                            labelFor: (item) => item,
                            onTap: (item) => ctrl.setSubject(item),
                          ),
                          const SizedBox(height: 8),
                          _buildYearRow(ctrl),
                          const SizedBox(height: 12),
                          if (!ctrl.isOnline) _buildOfflineBanner(ctrl),
                        ],
                      ),
                    ),
                  ),
                  if (ctrl.isLoadingVault)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(color: _gold),
                      ),
                    )
                  else if (!ctrl.isOnline)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(
                        icon: Icons.cloud_off,
                        title: 'No internet connection',
                        subtitle:
                            'Showing no files from the database. Connect to the internet to load exam papers.',
                        actionLabel: 'Retry',
                        onAction: () => ctrl.onExamVaultOpened(),
                      ),
                    )
                  else if (papers.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(
                        icon: Icons.filter_list_off,
                        title: 'No matching papers',
                        subtitle:
                            'Try adjusting your search or filter selections.',
                        actionLabel: 'Reset Filters',
                        onAction: ctrl.resetFilters,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverList.builder(
                        itemCount: papers.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildPaperCard(papers[index]),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            const BottomAnchorBanner(
              placement: AnchorBannerPlacement.examVault,
              backgroundColor: _bgNavy,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipRow({
    required List<String> items,
    required bool Function(String item) isSelected,
    required String Function(String item) labelFor,
    required void Function(String item) onTap,
  }) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = isSelected(item);
          return ChoiceChip(
            label: Text(labelFor(item)),
            selected: active,
            onSelected: (_) => onTap(item),
            selectedColor: _gold,
            backgroundColor: _cardNavy,
            labelStyle: TextStyle(
              color: active ? _bgNavy : Colors.white,
              fontWeight: active ? FontWeight.bold : FontWeight.w500,
              fontSize: 12,
            ),
            side: BorderSide(
              color: active ? _gold : Colors.white.withValues(alpha: 0.12),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          );
        },
      ),
    );
  }

  Widget _buildYearRow(LibraryController ctrl) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filterYears.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final year = _filterYears[index];
          final active = ctrl.selectedYear == year;
          return ChoiceChip(
            label: Text('$year'),
            selected: active,
            onSelected: (_) => ctrl.setYear(active ? null : year),
            selectedColor: _gold,
            backgroundColor: _cardNavy,
            labelStyle: TextStyle(
              color: active ? _bgNavy : Colors.white,
              fontWeight: active ? FontWeight.bold : FontWeight.w500,
              fontSize: 12,
            ),
            side: BorderSide(
              color: active ? _gold : Colors.white.withValues(alpha: 0.12),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfflineBanner(LibraryController ctrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.redAccent, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'No internet connection — showing no files from the database.',
              style: TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
          TextButton(
            onPressed: () => ctrl.onExamVaultOpened(),
            child: const Text(
              'Check',
              style: TextStyle(color: _gold, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaperCard(ExamPaper paper) {
    final qSaved = widget.controller.isDownloaded(
      paperId: paper.id,
      docType: 'q_paper',
    );
    final guideSaved = widget.controller.isDownloaded(
      paperId: paper.id,
      docType: 'marking_guide',
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardNavy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _gold.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        paper.code,
                        style: const TextStyle(
                          color: _gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${paper.level} • ${paper.year}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  paper.subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  paper.topics,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  paper.tag,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              _buildActionButton(
                label: qSaved ? 'Q Paper ✓' : 'Q Paper',
                subtitle: paper.hasQuestionPaper
                    ? (paper.questionPaperSize ?? 'PDF')
                    : 'Not available',
                icon: qSaved
                    ? Icons.check_circle_outline
                    : Icons.description_outlined,
                available: paper.hasQuestionPaper,
                onTap: () => _handleQuestionPaper(paper),
              ),
              const SizedBox(height: 8),
              _buildActionButton(
                label: guideSaved ? 'Marking Guide ✓' : 'Marking Guide',
                subtitle: paper.hasMarkingGuide
                    ? (paper.markingGuideSize ?? 'PDF')
                    : 'Not available',
                icon: guideSaved
                    ? Icons.check_circle_outline
                    : Icons.download_outlined,
                available: paper.hasMarkingGuide,
                onTap: () => _handleMarkingGuide(paper),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required String subtitle,
    required IconData icon,
    required bool available,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 118,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: available
              ? _bgNavy
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: available
                ? _gold.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: available ? _gold : Colors.white38,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: available ? Colors.white : Colors.white54,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: available ? Colors.white70 : Colors.redAccent,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 46, color: Colors.white38),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: _bgNavy,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
