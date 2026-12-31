import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onSignOut,
  });

  final VoidCallback onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  BusinessProfile _profile = const BusinessProfile();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final loaded = await BusinessProfile.load();
      if (!mounted) return;
      setState(() => _profile = loaded);
    } catch (_) {
      // Leave empty if storage is unavailable.
    }
  }

  Future<void> _openSettings() async {
    final updated = await Navigator.of(context).push<BusinessProfile>(
      MaterialPageRoute<BusinessProfile>(
        builder: (_) => const SettingsScreen(),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _profile.ownerName.isEmpty
        ? 'Transitio Account'
        : _profile.ownerName;
    final displayBusiness = _profile.businessName.isEmpty
        ? 'No business name set yet'
        : _profile.businessName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: _openSettings,
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined, color: AppTheme.navy),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.navy, AppTheme.royalBlue],
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayBusiness,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.royalBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_profile.email.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        _profile.email,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (_profile.phone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _profile.phone,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (_profile.address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _profile.address,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                onTap: _openSettings,
                leading: const Icon(
                  Icons.business_outlined,
                  color: AppTheme.royalBlue,
                ),
                title: const Text(
                  'Edit Business Details',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text(
                  'Owner name, business, email, phone & address',
                  style: TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.muted,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: widget.onSignOut,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
