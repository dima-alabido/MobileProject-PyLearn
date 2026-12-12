
import 'package:material_ui/material_ui.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  static const blue = Color(0xFF3989E8);

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            'تم استلام رسالتك',
            style: TextStyle(color: colors.onSurface),
          ),
          content: Text(
            'شكراً لتواصلك معنا! تم تجهيز رسالتك، '
            'وسيتم تفعيل إرسالها إلى فريق الدعم قريباً.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _emailController.clear();
                _messageController.clear();
              },
              child: const Text(
                'حسناً',
                style: TextStyle(color: blue),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final borderColor = colors.outlineVariant;
    final fieldColor = colors.surfaceContainerHighest;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'المساعدة والدعم',
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: theme.scaffoldBackgroundColor,
          foregroundColor: colors.onSurface,
          elevation: 0,
          iconTheme: IconThemeData(color: colors.onSurface),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(
              Icons.support_agent_rounded,
              size: 75,
              color: blue,
            ),
            const SizedBox(height: 16),

            Text(
              'كيف يمكننا مساعدتك؟',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              'ابحث عن إجابات للأسئلة الشائعة أو تواصل معنا.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),

            const SizedBox(height: 30),

            Text(
              'الأسئلة الشائعة',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 12),

            _faqItem(
              context,
              'كيف يمكنني إنشاء حساب؟',
              'افتح صفحة تسجيل الدخول، ثم اختر إنشاء حساب جديد وأدخل بياناتك.',
            ),

            _faqItem(
              context,
              'كيف يمكنني تسجيل الدخول؟',
              'أدخل بريدك الإلكتروني وكلمة المرور المسجلين في حسابك.',
            ),

            _faqItem(
              context,
              'ماذا أفعل إذا نسيت كلمة المرور؟',
              'انتقل إلى صفحة نسيت كلمة المرور واتبع تعليمات استعادة الحساب عند تفعيل الخدمة.',
            ),

            _faqItem(
              context,
              'كيف يمكنني تعديل معلوماتي الشخصية؟',
              'انتقل إلى الملف الشخصي واختر تعديل الملف الشخصي.',
            ),

            _faqItem(
              context,
              'كيف يمكنني تغيير كلمة المرور؟',
              'انتقل إلى الملف الشخصي واختر تغيير كلمة المرور.',
            ),

            _faqItem(
              context,
              'كيف يمكنني الوصول إلى إعدادات التطبيق؟',
              'انتقل إلى الملف الشخصي ثم اختر الإعدادات لتغيير تفضيلاتك.',
            ),

            const SizedBox(height: 28),

            Text(
              'تواصل معنا',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              'لم تجد إجابة لسؤالك؟ أرسل لنا رسالة وسنكون سعداء بمساعدتك.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),

            Form(
              key: _formKey,
              child: Card(
                color: colors.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'البريد الإلكتروني',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: colors.onSurface),
                        cursorColor: colors.primary,
                        decoration: InputDecoration(
                          hintText: 'أدخل بريدك الإلكتروني',
                          hintStyle: TextStyle(
                            color: colors.onSurfaceVariant,
                          ),
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: blue,
                          ),
                          filled: true,
                          fillColor: fieldColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: blue,
                              width: 1.7,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال البريد الإلكتروني';
                          }

                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                            return 'يرجى إدخال بريد إلكتروني صحيح';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'رسالتك',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _messageController,
                        maxLines: 5,
                        style: TextStyle(color: colors.onSurface),
                        cursorColor: colors.primary,
                        decoration: InputDecoration(
                          hintText: 'اكتب استفسارك أو المشكلة التي تواجهك...',
                          hintStyle: TextStyle(
                            color: colors.onSurfaceVariant,
                          ),
                          alignLabelWithHint: true,
                          filled: true,
                          fillColor: fieldColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: blue,
                              width: 1.7,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى كتابة رسالتك';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _sendMessage,
                          icon: const Icon(Icons.send_rounded),
                          label: const Text('إرسال الرسالة'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              'PyLearn - Learn Programming Easily',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faqItem(
    BuildContext context,
    String question,
    String answer,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: ExpansionTile(
        leading: const Icon(
          Icons.help_outline,
          color: blue,
        ),
        iconColor: colors.primary,
        collapsedIconColor: colors.onSurfaceVariant,
        title: Text(
          question,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
