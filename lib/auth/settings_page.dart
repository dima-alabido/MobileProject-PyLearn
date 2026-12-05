import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'العربية';

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              'إغلاق',
              style: TextStyle(color: Color(0xFF3989E8)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3989E8);
    const navy = Color(0xFF1D3557);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          title: const Text(
            'الإعدادات',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFF7F9FC),
          elevation: 0,
          iconTheme: const IconThemeData(color: navy),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'التفضيلات العامة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 12),

            Card(
              color: Colors.white,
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
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
            ),

            Card(
              color: Colors.white,
              elevation: 0,
              child: SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined, color: blue),
                title: const Text('الوضع الداكن'),
                subtitle: const Text('تغيير مظهر التطبيق'),
                value: _darkModeEnabled,
                activeThumbColor: blue,
                onChanged: (value) {
                  setState(() {
                    _darkModeEnabled = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'اللغة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 12),

            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.language, color: blue),
                title: const Text('لغة التطبيق'),
                trailing: DropdownButton<String>(
                  value: _selectedLanguage,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'العربية', child: Text('العربية')),
                    DropdownMenuItem(value: 'English', child: Text('English')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedLanguage = value;
                      });
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'حول التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 12),

            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.privacy_tip_outlined, color: blue),
                title: const Text('الخصوصية'),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: _showPrivacyDialog,
              ),
            ),

            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.info_outline, color: blue),
                title: const Text('عن PyLearn'),
                subtitle: const Text('الإصدار 1.0.0'),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'PyLearn',
                    applicationVersion: '1.0.0',
                    applicationLegalese: 'A platform for learning programming.',
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
