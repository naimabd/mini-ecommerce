import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = AppLocalizations.of(context)!;

    if (!authProvider.isAuthenticated) {
      return _buildUnauthenticatedView(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header - Compact horizontal layout
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        authProvider.user?.email.substring(0, 1).toUpperCase() ?? 'U',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // User info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authProvider.user?.email ?? 'User',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: authProvider.isAdmin
                                ? AppColors.accent.withOpacity(0.1)
                                : AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            authProvider.isAdmin ? l10n.admin : l10n.customer,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: authProvider.isAdmin
                                      ? AppColors.accent
                                      : AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Edit profile icon (optional visual element)
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.editProfileComingSoon)),
                      );
                    },
                    icon: Icon(
                      Icons.edit_outlined,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            _buildMenuSection(
              context,
              title: l10n.shopping,
              items: [
                _MenuItem(
                  icon: Icons.receipt_long_outlined,
                  title: l10n.myOrders,
                  subtitle: l10n.trackManageOrders,
                  onTap: () => context.go('/profile/orders'),
                ),
                _MenuItem(
                  icon: Icons.favorite_outline,
                  title: l10n.wishlist,
                  subtitle: l10n.savedItems,
                  onTap: () => context.go('/wishlist'),
                ),
                _MenuItem(
                  icon: Icons.location_on_outlined,
                  title: l10n.addresses,
                  subtitle: l10n.manageAddresses,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.addressesComingSoon)),
                    );
                  },
                ),
              ],
            ),

            _buildMenuSection(
              context,
              title: l10n.settings,
              items: [
                _MenuItem(
                  icon: themeProvider.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  title: l10n.darkMode,
                  subtitle: themeProvider.isDarkMode ? l10n.on : l10n.off,
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (_) => themeProvider.toggleTheme(),
                    activeColor: AppColors.accent,
                  ),
                  onTap: () => themeProvider.toggleTheme(),
                ),
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  title: l10n.notifications,
                  subtitle: l10n.manageNotifications,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.notificationsComingSoon)),
                    );
                  },
                ),
                _MenuItem(
                  icon: Icons.language_rounded,
                  title: l10n.language,
                  subtitle: localeProvider.getLanguageName(localeProvider.locale.languageCode),
                  trailing: _buildLanguageDropdown(context, localeProvider),
                  onTap: () => _showLanguageSelector(context, localeProvider),
                ),
              ],
            ),

            // Admin Section
            if (authProvider.isAdmin)
              _buildMenuSection(
                context,
                title: l10n.admin,
                items: [
                  _MenuItem(
                    icon: Icons.admin_panel_settings_outlined,
                    title: l10n.adminPanel,
                    subtitle: l10n.manageProductsOrders,
                    onTap: () => context.go('/admin'),
                    iconColor: AppColors.accent,
                  ),
                ],
              ),

            _buildMenuSection(
              context,
              title: l10n.support,
              items: [
                _MenuItem(
                  icon: Icons.help_outline_rounded,
                  title: l10n.helpSupport,
                  subtitle: l10n.getHelp,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.helpComingSoon)),
                    );
                  },
                ),
                _MenuItem(
                  icon: Icons.description_outlined,
                  title: l10n.termsConditions,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.privacyPolicy,
                  onTap: () {},
                ),
              ],
            ),

            // Logout Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: Text(l10n.signOut),
                        content: Text(l10n.signOutConfirm),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: Text(l10n.cancel),
                          ),
                          FilledButton(
                            onPressed: () {
                              authProvider.logout();
                              Navigator.pop(dialogContext);
                              context.go('/');
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.error,
                            ),
                            child: Text(l10n.signOut),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.signOut),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error.withOpacity(0.5)),
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),

            // App Version
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                '${l10n.version} 1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.4),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedView(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Sign In Prompt - Compact horizontal layout
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Avatar placeholder
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 28,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Welcome text & sign in button
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.welcome,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.signInDescription,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.6),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => context.go('/login?redirect=/profile'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: Text(l10n.signIn),
                  ),
                ],
              ),
            ),

            // Settings (available without auth)
            _buildMenuSection(
              context,
              title: l10n.settings,
              items: [
                _MenuItem(
                  icon: themeProvider.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  title: l10n.darkMode,
                  subtitle: themeProvider.isDarkMode ? l10n.on : l10n.off,
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (_) => themeProvider.toggleTheme(),
                    activeColor: AppColors.accent,
                  ),
                  onTap: () => themeProvider.toggleTheme(),
                ),
                _MenuItem(
                  icon: Icons.language_rounded,
                  title: l10n.language,
                  subtitle: localeProvider.getLanguageName(localeProvider.locale.languageCode),
                  trailing: _buildLanguageDropdown(context, localeProvider),
                  onTap: () => _showLanguageSelector(context, localeProvider),
                ),
              ],
            ),

            _buildMenuSection(
              context,
              title: l10n.support,
              items: [
                _MenuItem(
                  icon: Icons.help_outline_rounded,
                  title: l10n.helpSupport,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.description_outlined,
                  title: l10n.termsConditions,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.privacyPolicy,
                  onTap: () {},
                ),
              ],
            ),

            // App Version
            Padding(
              padding: const EdgeInsets.only(bottom: 24, top: 8),
              child: Text(
                '${l10n.version} 1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.4),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageDropdown(BuildContext context, LocaleProvider localeProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            localeProvider.getLanguageName(localeProvider.locale.languageCode),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.arrow_drop_down_rounded,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ],
      ),
    );
  }

  void _showLanguageSelector(BuildContext context, LocaleProvider localeProvider) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    l10n.language,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ...LocaleProvider.supportedLocales.map((locale) {
              final isSelected = localeProvider.locale.languageCode == locale.languageCode;
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.accent.withOpacity(0.1)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Center(
                    child: Text(
                      _getLanguageFlag(locale.languageCode),
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                title: Text(
                  localeProvider.getLanguageName(locale.languageCode),
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppColors.accent : null,
                  ),
                ),
                subtitle: Text(_getLanguageNativeName(locale.languageCode)),
                trailing: isSelected
                    ? Icon(Icons.check_circle_rounded, color: AppColors.accent)
                    : null,
                onTap: () {
                  localeProvider.setLocale(locale);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _getLanguageFlag(String code) {
    switch (code) {
      case 'en':
        return '🇺🇸';
      case 'ar':
        return '🇸🇦';
      default:
        return '🌐';
    }
  }

  String _getLanguageNativeName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      default:
        return code;
    }
  }

  Widget _buildMenuSection(
    BuildContext context, {
    required String title,
    required List<_MenuItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.5),
                ),
          ),
        ),
        ...items.map((item) => ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (item.iconColor ?? Theme.of(context).colorScheme.primary)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  item.icon,
                  color: item.iconColor ?? Theme.of(context).colorScheme.primary,
                  size: 22,
                ),
              ),
              title: Text(item.title),
              subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
              trailing: item.trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  ),
              onTap: item.onTap,
            )),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
  });
}
