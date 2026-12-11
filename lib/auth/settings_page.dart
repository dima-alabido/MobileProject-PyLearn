

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import 'welcome_page.dart';

class SettingsPage extends StatefulWidget {
  final Map<String, Object?> user;

  const SettingsPage({
    super.key,
    required this.user,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _isLoadingNotifications = true;
  bool _isDeletingAccount = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreference();
  }

  Future<void> _loadNotificationPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _notificationsEnabled =
            prefs.getBool('notifications_enabled') ?? true;
        _isLoadingNotifications = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingNotifications = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحميل إعدادات الإشعارات'),
        ),
      );
    }
  }

  Future<void> _updateNotificationPreference(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', value);

      if (!mounted) return;

      setState(() {
        _notificationsEnabled = value;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر حفظ إعدادات الإشعارات'),
        ),
      );
    }
  }

  Future<void> _updateDarkMode(bool value) async {
    try {
      await AppTheme.setDarkMode(value);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر حفظ إعدادات الوضع الداكن'),
        ),
      );
    }
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'الخصوصية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'يحرص PyLearn على حماية خصوصية المستخدمين '
          'ومعلوماتهم الشخصية. يتم استخدام بيانات الحساب '
          'لتوفير خدمات التطبيق وتحسين تجربة التعلم. '
          'يرجى الحفاظ على سرية معلومات تسجيل الدخول الخاصة بك.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'إغلاق',
              style: TextStyle(color: Color(0xFF3989E8)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    if (widget.user['role']?.toString() != 'student') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن حذف هذا الحساب من هذه الصفحة'),
        ),
      );
      return;
    }

    final userId = widget.user['id'];

    if (userId is! int) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحديد الحساب. يرجى تسجيل الدخول مجددًا'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'حذف الحساب',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'هل أنت متأكد أنك تريد حذف حسابك؟ '
          'سيتم تعطيل حسابك ومنعك من تسجيل الدخول. '
          'ستبقى بيانات الحساب محفوظة في النظام.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'حذف الحساب',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeletingAccount = true;
    });

    try {
      final updatedRows =
          await DatabaseHelper.instance.setUserActive(
        id: userId,
        active: false,
      );

      if (!mounted) return;

      if (updatedRows == 0) {
        setState(() {
          _isDeletingAccount = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لم يتم العثور على الحساب'),
          ),
        );
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const WelcomePage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isDeletingAccount = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر حذف الحساب. حاول مرة أخرى'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3989E8);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).colorScheme.surface;
    final textColor =
        isDark ? Colors.white : const Color(0xFF1D3557);
    final secondaryTextColor = isDark ? Colors.white70 : Colors.grey;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: Text(
            'الإعدادات',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: background,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _sectionTitle('التفضيلات العامة', textColor),
                const SizedBox(height: 12),
                Card(
                  color: cardColor,
                  elevation: 0,
                  child: SwitchListTile(
                    secondary: const Icon(
                      Icons.notifications_outlined,
                      color: blue,
                    ),
                    title: const Text('الإشعارات'),
                    subtitle: const Text('تفعيل أو إيقاف الإشعارات'),
                    value: _notificationsEnabled,
                    activeThumbColor: blue,
                    onChanged: _isLoadingNotifications
                        ? null
                        : _updateNotificationPreference,
                  ),
                ),
                Card(
                  color: cardColor,
                  elevation: 0,
                  child: ValueListenableBuilder<ThemeMode>(
                    valueListenable: AppTheme.mode,
                    builder: (context, themeMode, child) {
                      return SwitchListTile(
                        secondary: const Icon(
                          Icons.dark_mode_outlined,
                          color: blue,
                        ),
                        title: const Text('الوضع الداكن'),
                        subtitle: const Text('تغيير مظهر التطبيق'),
                        value: themeMode == ThemeMode.dark,
                        activeThumbColor: blue,
                        onChanged: _updateDarkMode,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle('اللغة', textColor),
                const SizedBox(height: 12),
                Card(
                  color: cardColor,
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Icons.language, color: blue),
                    title: const Text('لغة التطبيق'),
                    trailing: Text(
                      'العربية',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle('حول التطبيق', textColor),
                const SizedBox(height: 12),
                Card(
                  color: cardColor,
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(
                      Icons.privacy_tip_outlined,
                      color: blue,
                    ),
                    title: const Text('الخصوصية'),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: secondaryTextColor,
                    ),
                    onTap: _showPrivacyDialog,
                  ),
                ),
                Card(
                  color: cardColor,
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(
                      Icons.info_outline,
                      color: blue,
                    ),
                    title: const Text('عن PyLearn'),
                    subtitle: const Text('الإصدار 1.0.0'),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: secondaryTextColor,
                    ),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'PyLearn',
                        applicationVersion: '1.0.0',
                        applicationLegalese:
                            'A platform for learning programming.',
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle('إدارة الحساب', textColor),
                const SizedBox(height: 12),
                Card(
                  color: cardColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF713A40)
                          : const Color(0xFFFFDADA),
                    ),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    title: const Text(
                      'حذف الحساب',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'تعطيل حسابك ومنع تسجيل الدخول',
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: secondaryTextColor,
                    ),
                    onTap: _isDeletingAccount
                        ? null
                        : _confirmDeleteAccount,
                  ),
                ),
              ],
            ),
            if (_isDeletingAccount)
              Container(
                color: Colors.black26,
                child: const Center(
                  child: CircularProgressIndicator(color: blue),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }
}




