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
  static const navy = Color(0xFF1D3557);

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
      builder: (context) => AlertDialog(
        title: const Text('تم استلام رسالتك'),
        content: const Text(
          'شكراً لتواصلك معنا! تم تجهيز رسالتك، '
          'وسيتم تفعيل إرسالها إلى فريق الدعم قريباً.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _emailController.clear();
              _messageController.clear();
            },
            child: const Text('حسناً', style: TextStyle(color: blue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          title: const Text(
            'المساعدة والدعم',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFF7F9FC),
          elevation: 0,
          iconTheme: const IconThemeData(color: navy),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.support_agent_rounded, size: 75, color: blue),
            const SizedBox(height: 16),

            const Text(
              'كيف يمكننا مساعدتك؟',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 8),

            const Text(
              'ابحث عن إجابات للأسئلة الشائعة أو تواصل معنا.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            // Frequently Asked Questions
            const Text(
              'الأسئلة الشائعة',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 12),

            _faqItem(
              'كيف يمكنني إنشاء حساب؟',
              'افتح صفحة تسجيل الدخول، ثم اختر إنشاء حساب جديد وأدخل بياناتك.',
            ),

            _faqItem(
              'كيف يمكنني تسجيل الدخول؟',
              'أدخل بريدك الإلكتروني وكلمة المرور المسجلين في حسابك.',
            ),

            _faqItem(
              'ماذا أفعل إذا نسيت كلمة المرور؟',
              'انتقل إلى صفحة نسيت كلمة المرور واتبع تعليمات استعادة الحساب عند تفعيل الخدمة.',
            ),

            _faqItem(
              'كيف يمكنني تعديل معلوماتي الشخصية؟',
              'انتقل إلى الملف الشخصي واختر تعديل الملف الشخصي.',
            ),

            _faqItem(
              'كيف يمكنني تغيير كلمة المرور؟',
              'انتقل إلى الملف الشخصي واختر تغيير كلمة المرور.',
            ),

            _faqItem(
              'كيف يمكنني الوصول إلى إعدادات التطبيق؟',
              'انتقل إلى الملف الشخصي ثم اختر الإعدادات لتغيير تفضيلاتك.',
            ),

            const SizedBox(height: 28),

            // Contact Support
            const Text(
              'تواصل معنا',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 8),

            const Text(
              'لم تجد إجابة لسؤالك؟ أرسل لنا رسالة وسنكون سعداء بمساعدتك.',
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 14),

            Form(
              key: _formKey,
              child: Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE8EDF4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'البريد الإلكتروني',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'أدخل بريدك الإلكتروني',
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: blue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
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

                      const Text(
                        'رسالتك',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _messageController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'اكتب استفسارك أو المشكلة التي تواجهك...',
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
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

            const Center(
              child: Text(
                'PyLearn - Learn Programming Easily',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faqItem(String question, String answer) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE8EDF4)),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.help_outline, color: blue),
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600, color: navy),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: const TextStyle(color: Colors.grey, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}
