import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/ad_consent_service.dart';
import '../state/library_controller.dart';
import '../widgets/bottom_anchor_banner.dart';

class ProfileTab extends StatelessWidget {
  final LibraryController controller;

  const ProfileTab({
    super.key,
    required this.controller,
  });

  static const Color navyBg = Color(0xFF121622);
  static const Color cardBg = Color(0xFF1A2030);
  static const Color goldAccent = Color(0xFFD99B26);

  static const String _appName = 'Crane Vault';
  static const String _appVersion = 'v1.0.0';
  static const String _developerName = 'Galvin Okello John';
  static const String _supportEmail = 'galvinco8989@gmail.com';
  static const String _privacyPolicyUrl = 'https://galvinco.github.io/privacy.html';
  static const String _aboutTermsUrl = 'https://galvinco.github.io/about.html';

  Future<void> _openExternalUrl(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showSnack(context, 'Unable to open link.');
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await Clipboard.setData(ClipboardData(text: rawUrl));
        _showSnack(context, 'Link copied to clipboard.');
      }
    } catch (_) {
      if (context.mounted) {
        await Clipboard.setData(ClipboardData(text: rawUrl));
        _showSnack(context, 'Link copied to clipboard.');
      }
    }
  }

  Future<void> _openAdConsentPreferences(BuildContext context) async {
    if (!AdConsentService.isPrivacyOptionsRequired.value) {
      _showSnack(
        context,
        'No regional ad consent choices are required for your current location.',
      );
      return;
    }

    final errorMessage = await AdConsentService.showPrivacyOptionsForm();
    if (!context.mounted) return;

    if (errorMessage != null && errorMessage.isNotEmpty) {
      _showSnack(context, 'Unable to open Ad Consent Preferences.');
    } else {
      _showSnack(context, 'Ad consent preferences updated.');
    }
  }

  Future<void> _contactSupport(BuildContext context) async {
    final mailUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': '$_appName ($_appVersion) Support & Feedback',
        'body': 'Hello $_developerName,\n\n'
            'Message / Issue Details:\n\n'
            '---\nApp: $_appName ($_appVersion)\n',
      },
    );

    try {
      final launched = await launchUrl(
        mailUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await Clipboard.setData(ClipboardData(text: _supportEmail));
        _showSnack(
          context,
          'No mail app found. Copied $_supportEmail to clipboard.',
        );
      }
    } catch (_) {
      if (context.mounted) {
        await Clipboard.setData(ClipboardData(text: _supportEmail));
        _showSnack(
          context,
          'No mail app found. Copied $_supportEmail to clipboard.',
        );
      }
    }
  }

  Future<void> _confirmClearReadingProgress(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          title: const Text(
            'Clear Reading Progress?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'This resets your saved reading percentages and removes your recent Continue Revising item.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Clear',
                style: TextStyle(color: goldAccent, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await controller.clearReadingProgress();
      if (context.mounted) {
        _showSnack(context, 'Reading progress cleared.');
      }
    }
  }

  Future<void> _confirmClearOfflineCache(
    BuildContext context, {
    required int savedCount,
    required String storageUsed,
  }) async {
    if (savedCount == 0) {
      _showSnack(context, 'Offline cache is already empty.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          title: const Text(
            'Clear Offline Cache?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Remove $savedCount saved offline ${savedCount == 1 ? 'paper' : 'papers'} and free up $storageUsed on this device?',
            style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Clear Cache',
                style: TextStyle(color: goldAccent, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await controller.clearOfflineCache();
      if (context.mounted) {
        _showSnack(context, 'Offline cache cleared.');
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          title: Row(
            children: [
              const Icon(Icons.auto_stories, color: goldAccent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'About $_appName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Version $_appVersion • $_developerName',
                style: const TextStyle(
                  color: goldAccent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '$_appName is a mobile academic library and exam revision companion for browsing past examination papers, marking guides, and reading saved PDFs offline.',
                style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 12),
              const Text(
                'Materials are provided for personal educational revision. Support: $_supportEmail',
                style: TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.4),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _openExternalUrl(context, _aboutTermsUrl);
              },
              child: const Text(
                'Full About & Terms',
                style: TextStyle(color: goldAccent),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Close',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final savedCount = controller.offlineItems.length;
    final storageUsed = controller.formattedOfflineStorageUsed;

    return Scaffold(
      backgroundColor: navyBg,
      appBar: AppBar(
        backgroundColor: navyBg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: goldAccent.withValues(alpha: 0.35),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                _buildHeaderCard(
                  savedCount: savedCount,
                  storageUsed: storageUsed,
                ),
                const SizedBox(height: 24),
                const _SectionLabel(title: 'STORAGE & DATA'),
                const SizedBox(height: 10),
                _buildStorageDataGroup(
                  context,
                  savedCount: savedCount,
                  storageUsed: storageUsed,
                ),
                const SizedBox(height: 24),
                const _SectionLabel(title: 'LEGAL & SUPPORT'),
                const SizedBox(height: 10),
                _buildLegalSupportGroup(context),
              ],
            ),
          ),
          const BottomAnchorBanner(
            placement: AnchorBannerPlacement.profile,
            backgroundColor: navyBg,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard({
    required int savedCount,
    required String storageUsed,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: goldAccent.withValues(alpha: 0.16),
              border: Border.all(color: goldAccent, width: 2),
            ),
            child: const Icon(
              Icons.person,
              size: 40,
              color: goldAccent,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Student Reader',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: goldAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: goldAccent.withValues(alpha: 0.45)),
            ),
            child: const Text(
              'Exam Revision Mode',
              style: TextStyle(
                color: goldAccent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$savedCount Saved Papers • $storageUsed Used',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageDataGroup(
    BuildContext context, {
    required int savedCount,
    required String storageUsed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          _ProfileActionTile(
            icon: Icons.history,
            title: 'Clear Reading Progress',
            subtitle: 'Reset saved progress & recent paper',
            trailingIcon: Icons.refresh,
            onTap: () => _confirmClearReadingProgress(context),
          ),
          _TileDivider(),
          _ProfileActionTile(
            icon: Icons.sd_storage_outlined,
            title: 'Clear Offline Cache',
            subtitle: '$savedCount saved ${savedCount == 1 ? 'file' : 'files'} on device',
            trailingText: storageUsed,
            trailingColor: goldAccent,
            onTap: () => _confirmClearOfflineCache(
              context,
              savedCount: savedCount,
              storageUsed: storageUsed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalSupportGroup(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          _ProfileActionTile(
            icon: Icons.shield_outlined,
            title: 'Privacy Policy',
            subtitle: 'How data and offline files are handled',
            onTap: () => _openExternalUrl(context, _privacyPolicyUrl),
          ),
          _TileDivider(),
          ValueListenableBuilder<bool>(
            valueListenable: AdConsentService.isPrivacyOptionsRequired,
            builder: (context, isRequired, _) {
              return _ProfileActionTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Ad Consent Preferences',
                subtitle: isRequired
                    ? 'Manage personalized ad privacy choices'
                    : 'Review ad privacy & consent status',
                onTap: () => _openAdConsentPreferences(context),
              );
            },
          ),
          _TileDivider(),
          _ProfileActionTile(
            icon: Icons.mail_outline,
            title: 'Report an Issue / Contact Support',
            subtitle: _supportEmail,
            onTap: () => _contactSupport(context),
          ),
          _TileDivider(),
          _ProfileActionTile(
            icon: Icons.info_outline,
            title: 'About $_appName',
            subtitle: '$_appVersion • Terms & Disclaimer',
            trailingText: _appVersion,
            onTap: () => _showAboutDialog(context),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white60,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Color? trailingColor;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _ProfileActionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.trailingColor,
    this.trailingIcon = Icons.chevron_right,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTrailingColor = trailingColor ?? Colors.white54;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(color: Colors.white54, fontSize: 12.5),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: TextStyle(
                color: effectiveTrailingColor,
                fontSize: 13,
                fontWeight: trailingColor != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Icon(
            trailingIcon,
            size: trailingIcon == Icons.chevron_right ? 24 : 20,
            color: effectiveTrailingColor,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _TileDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 54,
      endIndent: 16,
      color: Colors.white.withValues(alpha: 0.07),
    );
  }
}




