
import 'package:material_ui/material_ui.dart';

import 'edit_profile_page.dart';
import 'change_password_page.dart';
import 'settings_page.dart';
import 'help_support_page.dart';
import 'welcome_page.dart';

class ProfilePage extends StatefulWidget {
  final Map<String, Object?> user;

  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Map<String, Object?> currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = Map<String, Object?>.from(widget.user);
  }

  Future<void> _editProfile() async {
    final updatedUser = await Navigator.push<Map<String, Object?>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(user: currentUser),
      ),
    );

    if (updatedUser != null && mounted) {
      setState(() {
        currentUser = updatedUser;
      });
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const WelcomePage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3989E8);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final background = theme.scaffoldBackgroundColor;
    final cardColor = theme.colorScheme.surface;
    final textColor = isDark
        ? Colors.white
        : const Color(0xFF1D3557);
    final secondaryTextColor =
        isDark ? Colors.white70 : Colors.grey;

    final borderColor = isDark
        ? const Color(0xFF344252)
        : const Color(0xFFE8EDF4);

    final avatarBackground = isDark
        ? const Color(0xFF263B55)
        : const Color(0xFFE5F0FF);

    final name = currentUser['name']?.toString() ?? '';
    final email = currentUser['email']?.toString() ?? '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: Text(
            'الملف الشخصي',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: background,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                CircleAvatar(
                  radius: 55,
                  backgroundColor: avatarBackground,
                  child: const Icon(
                    Icons.person_rounded,
                    size: 65,
                    color: blue,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  name,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  email,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: avatarBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'طالب',
                    style: TextStyle(
                      color: blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                _profileOption(
                  context: context,
                  icon: Icons.edit_outlined,
                  title: 'تعديل الملف الشخصي',
                  onTap: _editProfile,
                  cardColor: cardColor,
                  textColor: textColor,
                  borderColor: borderColor,
                  secondaryTextColor: secondaryTextColor,
                ),

                _profileOption(
                  context: context,
                  icon: Icons.lock_outline,
                  title: 'تغيير كلمة المرور',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangePasswordPage(
                          user: currentUser,
                        ),
                      ),
                    );
                  },
                  cardColor: cardColor,
                  textColor: textColor,
                  borderColor: borderColor,
                  secondaryTextColor: secondaryTextColor,
                ),

                _profileOption(
                  context: context,
                  icon: Icons.settings_outlined,
                  title: 'الإعدادات',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SettingsPage(
                          user: currentUser,
                        ),
                      ),
                    );
                  },
                  cardColor: cardColor,
                  textColor: textColor,
                  borderColor: borderColor,
                  secondaryTextColor: secondaryTextColor,
                ),

                _profileOption(
                  context: context,
                  icon: Icons.help_outline,
                  title: 'المساعدة والدعم',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HelpSupportPage(),
                      ),
                    );
                  },
                  cardColor: cardColor,
                  textColor: textColor,
                  borderColor: borderColor,
                  secondaryTextColor: secondaryTextColor,
                ),

                const SizedBox(height: 15),

                _profileOption(
                  context: context,
                  icon: Icons.logout,
                  title: 'تسجيل الخروج',
                  iconColor: Colors.red,
                  titleColor: Colors.red,
                  onTap: _logout,
                  cardColor: cardColor,
                  textColor: textColor,
                  borderColor: borderColor,
                  secondaryTextColor: secondaryTextColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color cardColor,
    required Color textColor,
    required Color borderColor,
    required Color secondaryTextColor,
    Color iconColor = const Color(0xFF3989E8),
    Color? titleColor,
  }) {
    return Card(
      color: cardColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: TextStyle(
            color: titleColor ?? textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: secondaryTextColor,
        ),
        onTap: onTap,
      ),
    );
  }
}
