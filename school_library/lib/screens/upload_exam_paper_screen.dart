import 'package:flutter/material.dart';

class UploadExamPaperScreen extends StatefulWidget {
  const UploadExamPaperScreen({super.key});

  @override
  State<UploadExamPaperScreen> createState() => _UploadExamPaperScreenState();
}

enum _AccessGateMode { rewardedAd, subscription }

class _UploadExamPaperScreenState extends State<UploadExamPaperScreen> {
  static const Color _bgNavy = Color(0xFF121622);
  static const Color _cardSurface = Color(0xFF1A2030);
  static const Color _goldAccent = Color(0xFFD99B26);

  static const List<String> _levels = ['O LEVEL', 'A LEVEL', 'OTHER'];
  static const List<String> _subjects = [
    'Mathematics',
    'Applied Mathematics',
    'Physics',
    'Chemistry',
    'Entrepreneurship',
    'OTHER SUBJECTS',
  ];
  static const List<int> _years = [2026, 2027, 2028, 2029, 2030];

  final _codeController = TextEditingController(text: 'P425/2');
  final _titleController = TextEditingController(text: 'APPLIED MATHEMATICS');
  final _customLevelController = TextEditingController();
  final _customSubjectController = TextEditingController();
  final _topicsController = TextEditingController(text: 'STATISTICS & MECHANICS');

  String _selectedLevel = 'A LEVEL';
  String _selectedSubject = 'Applied Mathematics';
  int _selectedYear = 2026;

  String? _questionPaperName = 'P425_2_Question_Paper.pdf';
  String? _questionPaperSize = '340 KB';
  String? _markingGuideName;
  String? _markingGuideSize;

  _AccessGateMode _gateMode = _AccessGateMode.rewardedAd;
  String _selectedPlan = 'monthly_5';
  bool _rewardedAdUnlocked = false;
  bool _hasActiveSubscription = false;

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _customLevelController.dispose();
    _customSubjectController.dispose();
    _topicsController.dispose();
    super.dispose();
  }

  void _closeScreen() {
    Navigator.of(context).pop(false);
  }

  void _pickPlaceholderFile({required bool isMarkingGuide}) {
    setState(() {
      if (isMarkingGuide) {
        _markingGuideName = 'P425_2_Marking_Guide.pdf';
        _markingGuideSize = '215 KB';
      } else {
        _questionPaperName = 'P425_2_Question_Paper.pdf';
        _questionPaperSize = '340 KB';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isMarkingGuide
              ? 'Placeholder marking guide attached (picker wired tomorrow).'
              : 'Placeholder question paper attached (picker wired tomorrow).',
        ),
      ),
    );
  }

  void _handleRewardedPlaceholder() {
    setState(() {
      _gateMode = _AccessGateMode.rewardedAd;
      _rewardedAdUnlocked = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Start.io rewarded ad placeholder unlocked for UI preview.'),
      ),
    );
  }

  void _handleSubmitPlaceholder() {
    final bool isUnlocked = _hasActiveSubscription ||
        (_gateMode == _AccessGateMode.rewardedAd && _rewardedAdUnlocked);

    if (!isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Complete a rewarded ad or select a Mobile Money pass before submitting.',
          ),
        ),
      );
      return;
    }

    final resolvedLevel = _selectedLevel == 'OTHER'
        ? _customLevelController.text.trim()
        : _selectedLevel;
    final resolvedSubject = _selectedSubject == 'OTHER SUBJECTS'
        ? _customSubjectController.text.trim()
        : _selectedSubject;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'UI preview ready: ${_codeController.text.trim()} | $resolvedLevel | $resolvedSubject | $_selectedYear (DB upload wired tomorrow).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canSubmit = _hasActiveSubscription ||
        (_gateMode == _AccessGateMode.rewardedAd && _rewardedAdUnlocked);

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: _bgNavy,
        appBar: AppBar(
          backgroundColor: _bgNavy,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            'Upload Paper',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
          ),
          actions: [
            IconButton(
              onPressed: _closeScreen,
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: 'Close',
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _SectionCard(
                color: _cardSurface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel('Paper Code *'),
                    _DarkInput(controller: _codeController, hint: 'e.g. P425/2'),
                    const SizedBox(height: 14),
                    const _FieldLabel('Title *'),
                    _DarkInput(
                      controller: _titleController,
                      hint: 'e.g. APPLIED MATHEMATICS',
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Level *'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _levels.map((level) {
                        final selected = _selectedLevel == level;
                        return ChoiceChip(
                          label: Text(level),
                          selected: selected,
                          selectedColor: _goldAccent,
                          backgroundColor: _bgNavy,
                          labelStyle: TextStyle(
                            color: selected ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedLevel = level),
                        );
                      }).toList(),
                    ),
                    if (_selectedLevel == 'OTHER') ...[
                      const SizedBox(height: 10),
                      _DarkInput(
                        controller: _customLevelController,
                        hint: 'Enter custom level (e.g. DIPLOMA / VOCATIONAL)',
                      ),
                    ],
                    const SizedBox(height: 16),
                    const _FieldLabel('Subject *'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _subjects.map((subject) {
                        final selected = _selectedSubject == subject;
                        return ChoiceChip(
                          label: Text(subject),
                          selected: selected,
                          selectedColor: _goldAccent,
                          backgroundColor: _bgNavy,
                          labelStyle: TextStyle(
                            color: selected ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedSubject = subject),
                        );
                      }).toList(),
                    ),
                    if (_selectedSubject == 'OTHER SUBJECTS') ...[
                      const SizedBox(height: 10),
                      _DarkInput(
                        controller: _customSubjectController,
                        hint: 'Enter custom subject name',
                      ),
                    ],
                    const SizedBox(height: 16),
                    const _FieldLabel('Year *'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _years.map((year) {
                        final selected = _selectedYear == year;
                        return ChoiceChip(
                          label: Text('$year'),
                          selected: selected,
                          selectedColor: _goldAccent,
                          backgroundColor: _bgNavy,
                          labelStyle: TextStyle(
                            color: selected ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedYear = year),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Topics *'),
                    _DarkInput(
                      controller: _topicsController,
                      hint: 'e.g. STATISTICS & MECHANICS',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                color: _cardSurface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Attachments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _AttachmentTile(
                      title: 'Question Paper PDF',
                      badge: 'Required',
                      fileName: _questionPaperName,
                      fileSize: _questionPaperSize,
                      accentColor: _goldAccent,
                      onTap: () => _pickPlaceholderFile(isMarkingGuide: false),
                    ),
                    const SizedBox(height: 10),
                    _AttachmentTile(
                      title: 'Marking Guide PDF',
                      badge: 'Optional',
                      fileName: _markingGuideName,
                      fileSize: _markingGuideSize,
                      accentColor: _goldAccent,
                      onTap: () => _pickPlaceholderFile(isMarkingGuide: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                color: _cardSurface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Submission Access Gate',
                      style: TextStyle(
                        color: _goldAccent,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RadioListTile<_AccessGateMode>(
                      value: _AccessGateMode.rewardedAd,
                      groupValue: _gateMode,
                      activeColor: _goldAccent,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Watch Rewarded Ad (Start.io)',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        _rewardedAdUnlocked
                            ? 'Placeholder ad unlocked for preview'
                            : 'Watch a rewarded ad to unlock upload',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      onChanged: (val) {
                        if (val != null) setState(() => _gateMode = val);
                      },
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _handleRewardedPlaceholder,
                        icon: const Icon(
                          Icons.play_circle_outline,
                          color: _goldAccent,
                        ),
                        label: Text(
                          _rewardedAdUnlocked
                              ? 'Ad Unlocked (Preview)'
                              : 'Preview Rewarded Ad Gate',
                          style: const TextStyle(color: _goldAccent),
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white12, height: 22),
                    RadioListTile<_AccessGateMode>(
                      value: _AccessGateMode.subscription,
                      groupValue: _gateMode,
                      activeColor: _goldAccent,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Mobile Money Subscriber Pass',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        _hasActiveSubscription
                            ? 'Subscription active (placeholder)'
                            : 'Pay directly to Mobile Money to skip ads',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      onChanged: (val) {
                        if (val != null) setState(() => _gateMode = val);
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('\$5.00 / Month'),
                            selected: _selectedPlan == 'monthly_5',
                            selectedColor: _goldAccent,
                            backgroundColor: _bgNavy,
                            onSelected: (_) => setState(() {
                              _gateMode = _AccessGateMode.subscription;
                              _selectedPlan = 'monthly_5';
                            }),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('\$11.52 / Year'),
                            selected: _selectedPlan == 'yearly_11_52',
                            selectedColor: _goldAccent,
                            backgroundColor: _bgNavy,
                            onSelected: (_) => setState(() {
                              _gateMode = _AccessGateMode.subscription;
                              _selectedPlan = 'yearly_11_52';
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _gateMode = _AccessGateMode.subscription;
                          _hasActiveSubscription = !_hasActiveSubscription;
                        });
                      },
                      child: Text(
                        _hasActiveSubscription
                            ? 'Toggle Off Subscription Preview'
                            : 'Preview Active Subscription State',
                        style: const TextStyle(color: _goldAccent),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _handleSubmitPlaceholder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canSubmit ? _goldAccent : Colors.white24,
                    foregroundColor: canSubmit ? Colors.black : Colors.white70,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: const Text(
                    'Submit to Exam Vault',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Color color;
  final Widget child;

  const _SectionCard({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DarkInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _DarkInput({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF121622),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white12),
        ),
      ),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  final String title;
  final String badge;
  final String? fileName;
  final String? fileSize;
  final Color accentColor;
  final VoidCallback onTap;

  const _AttachmentTile({
    required this.title,
    required this.badge,
    required this.fileName,
    required this.fileSize,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = fileName != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF121622),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile ? accentColor.withValues(alpha: 0.6) : Colors.white12,
          ),
        ),
        child: Row(
          children: [
            Icon(
              hasFile ? Icons.picture_as_pdf : Icons.upload_file_outlined,
              color: accentColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasFile ? fileName! : 'Tap to select $title',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    hasFile ? '$title • ${fileSize ?? ''}' : badge,
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              badge,
              style: TextStyle(
                color: accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


