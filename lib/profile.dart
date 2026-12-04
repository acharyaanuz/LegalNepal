import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'models.dart';
import 'services/auth_provider.dart';
import 'services/app_settings.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Profile',
        showBackButton: true,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.user;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile header
                Center(
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 56,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.1),
                            backgroundImage: user?.avatarUrl != null &&
                                    user!.avatarUrl!.isNotEmpty
                                ? NetworkImage(user.avatarUrl!)
                                : null,
                            child: (user?.avatarUrl == null ||
                                    user!.avatarUrl!.isEmpty)
                                ? Text(
                                    user?.fullName
                                            .split(' ')
                                            .map((n) => n[0])
                                            .take(2)
                                            .join()
                                            .toUpperCase() ??
                                        'U',
                                    style: const TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.backgroundWhite, width: 3),
                              ),
                              child: const Icon(Icons.edit,
                                  size: 18, color: AppColors.textWhite),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user?.fullName ?? 'User',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            user?.role == 'lawyer' ? Icons.gavel : Icons.person,
                            size: 16,
                            color: AppColors.textMedium,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            user?.role == 'lawyer' ? 'Lawyer' : 'Client',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textMedium),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user?.emailOrPhone ?? '',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textMedium),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Account section
                const _SectionHeader(title: 'Account'),
                _SettingsTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  onTap: () => _showEditProfileDialog(context, user),
                ),
                _SettingsTile(
                  icon: Icons.lock_outline,
                  title: 'Change Password',
                  subtitle: 'Update your login credentials',
                  onTap: () => _showChangePasswordDialog(context),
                ),
                _SettingsTile(
                  icon: Icons.verified_user_outlined,
                  title: 'Verify Identity',
                  subtitle: 'Get verified to build trust',
                  trailing: user?.role == 'lawyer' && !(user?.verified ?? false)
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Pending',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warning)),
                        )
                      : user?.verified == true
                          ? const Icon(Icons.verified,
                              color: AppColors.success, size: 20)
                          : null,
                  onTap: () {
                    if (user?.role == 'lawyer') {
                      Navigator.pushNamed(context, '/lawyer-profile');
                    } else {
                      _showInfo(context, 'Identity verification',
                          'Identity verification is available for lawyer accounts.');
                    }
                  },
                ),
                const SizedBox(height: 8),
                const Divider(color: AppColors.borderLight),
                const SizedBox(height: 8),

                // Preferences section
                const _SectionHeader(title: 'Preferences'),
                _SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle:
                      'Preference only; alert delivery is not configured yet',
                  trailing: Switch(
                    value: settings.notificationsEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: settings.setNotificationsEnabled,
                  ),
                  onTap: () => settings
                      .setNotificationsEnabled(!settings.notificationsEnabled),
                ),
                _SettingsTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  subtitle: 'Use dark theme',
                  trailing: Switch(
                    value: settings.darkModeEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: settings.setDarkModeEnabled,
                  ),
                  onTap: () =>
                      settings.setDarkModeEnabled(!settings.darkModeEnabled),
                ),
                _SettingsTile(
                  icon: Icons.fingerprint,
                  title: 'Biometric Login',
                  subtitle: 'Use fingerprint or face ID',
                  trailing: const Text('Unavailable'),
                  onTap: () => _showInfo(context, 'Biometric login',
                      'Biometric login is not configured for this app yet.'),
                ),
                _SettingsTile(
                  icon: Icons.language_outlined,
                  title: 'Language',
                  subtitle: 'English',
                  trailing: const Icon(Icons.arrow_forward_ios,
                      size: 16, color: AppColors.textLight),
                  onTap: () => _showInfo(context, 'Language',
                      'English is currently the only available language.'),
                ),
                const SizedBox(height: 8),
                const Divider(color: AppColors.borderLight),
                const SizedBox(height: 8),

                // Legal & Support section
                const _SectionHeader(title: 'Legal & Support'),
                _SettingsTile(
                  icon: Icons.article_outlined,
                  title: 'Terms of Service',
                  subtitle: 'Read our terms and conditions',
                  onTap: () => _showInfo(context, 'Terms of Service',
                      'Terms of Service have not been published in this app yet.'),
                ),
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'How we protect your data',
                  onTap: () => _showInfo(context, 'Privacy Policy',
                      'A verified Privacy Policy has not been published in this app yet.'),
                ),
                _SettingsTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'Get help or contact us',
                  onTap: () => _showInfo(context, 'Help & Support',
                      'Support contact details have not been configured yet.'),
                ),
                _SettingsTile(
                  icon: Icons.star_outline,
                  title: 'Rate App',
                  subtitle: 'Share your experience',
                  onTap: () => _showInfo(context, 'Rate App',
                      'App store listing is not configured yet.'),
                ),
                const SizedBox(height: 8),
                const Divider(color: AppColors.borderLight),
                const SizedBox(height: 8),

                // Danger zone
                const _SectionHeader(
                    title: 'Danger Zone', color: AppColors.error),
                _SettingsTile(
                  icon: Icons.logout,
                  title: 'Log Out',
                  subtitle: 'Sign out of your account',
                  iconColor: AppColors.error,
                  textColor: AppColors.error,
                  onTap: () => _showLogoutDialog(context, auth),
                ),
                _SettingsTile(
                  icon: Icons.delete_outline,
                  title: 'Delete Account',
                  subtitle: 'Permanently delete your account and data',
                  iconColor: AppColors.error,
                  textColor: AppColors.error,
                  onTap: () => _showDeleteAccountDialog(context),
                ),

                const SizedBox(height: 32),
                // Version
                Center(
                  child: Text(
                    'Version 1.0.0',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textLight),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'LegalNepal © 2026',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textLight),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, User? user) {
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final emailController =
        TextEditingController(text: user?.emailOrPhone ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: nameController,
              label: 'Full Name',
              prefixIcon: Icons.person_outlined,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: emailController,
              label: 'Email or Phone',
              prefixIcon: Icons.email_outlined,
              enabled: false,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                nameController.dispose();
                emailController.dispose();
              },
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await context
                    .read<AuthProvider>()
                    .updateName(nameController.text);
                if (!context.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated.')));
                nameController.dispose();
                emailController.dispose();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: currentController,
                  label: 'Current Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: obscureCurrent,
                  suffixIcon: IconButton(
                    icon: Icon(obscureCurrent
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setState(() => obscureCurrent = !obscureCurrent),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: newController,
                  label: 'New Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: obscureNew,
                  suffixIcon: IconButton(
                    icon: Icon(
                        obscureNew ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => obscureNew = !obscureNew),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: confirmController,
                  label: 'Confirm New Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: obscureConfirm,
                  suffixIcon: IconButton(
                    icon: Icon(obscureConfirm
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setState(() => obscureConfirm = !obscureConfirm),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  currentController.dispose();
                  newController.dispose();
                  confirmController.dispose();
                },
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (newController.text != confirmController.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Passwords do not match'),
                        backgroundColor: AppColors.error),
                  );
                  return;
                }
                try {
                  await context.read<AuthProvider>().changePassword(
                      currentController.text, newController.text);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password updated.')));
                  currentController.dispose();
                  newController.dispose();
                  confirmController.dispose();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                }
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await auth.logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final passwordController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Account',
            style: TextStyle(color: AppColors.error)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'This permanently deletes your account and associated data. Enter your password to confirm.'),
          const SizedBox(height: 12),
          AppTextField(
              controller: passwordController,
              label: 'Password',
              obscureText: true),
        ]),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                passwordController.dispose();
              },
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await context
                    .read<AuthProvider>()
                    .deleteAccount(passwordController.text);
                if (!context.mounted) return;
                Navigator.pop(dialogContext);
                Navigator.pushNamedAndRemoveUntil(
                    context, '/onboarding', (route) => false);
                passwordController.dispose();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'))
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color? color;

  const _SectionHeader({required this.title, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color ?? AppColors.textMedium,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
      ),
      title: Text(title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: textColor ?? AppColors.textDark,
              )),
      subtitle: Text(subtitle,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textMedium)),
      trailing: trailing ??
          const Icon(Icons.arrow_forward_ios,
              size: 16, color: AppColors.textLight),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      minLeadingWidth: 0,
    );
  }
}
