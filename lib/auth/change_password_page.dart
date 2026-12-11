import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import 'services/password_service.dart';

class ChangePasswordPage extends StatefulWidget {
  final Map<String, Object?> user;

  const ChangePasswordPage({super.key, required this.user});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final DatabaseHelper _database = DatabaseHelper.instance;

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = widget.user['id'];

    if (userId is! int) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر العثور على بيانات المستخدم')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Get the current password hash and salt from SQLite.
      final db = await _database.database;

      final results = await db.query(
        'users',
        columns: ['password_hash', 'password_salt'],
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      if (results.isEmpty) {
        throw Exception('User not found');
      }

      final storedHash = results.first['password_hash'] as String;
      final storedSalt = results.first['password_salt'] as String;

      // Verify the current password.
      final isPasswordCorrect = await PasswordService.verifyPassword(
        password: _currentPasswordController.text,
        storedHash: storedHash,
        storedSalt: storedSalt,
      );

      if (!isPasswordCorrect) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('كلمة المرور الحالية غير صحيحة')),
        );
        return;
      }

      // Hash the new password with a new salt.
      final passwordData = await PasswordService.hashPassword(
        _newPasswordController.text,
      );

      // Save the new password hash and salt.
      final rowsUpdated = await _database.updatePassword(
        id: userId,
        passwordHash: passwordData['hash']!,
        passwordSalt: passwordData['salt']!,
      );

      if (rowsUpdated == 0) {
        throw Exception('Password update failed');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تغيير كلمة المرور بنجاح')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدث خطأ أثناء تغيير كلمة المرور')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _passwordField({
    required String label,
    required TextEditingController controller,
    required bool hidden,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: hidden,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF3989E8)),
        suffixIcon: IconButton(
          icon: Icon(hidden ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: validator,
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
            'تغيير كلمة المرور',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFF7F9FC),
          elevation: 0,
          iconTheme: const IconThemeData(color: navy),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.security_rounded, size: 75, color: blue),
                  const SizedBox(height: 20),

                  const Text(
                    'حافظ على أمان حسابك',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 30),

                  _passwordField(
                    label: 'كلمة المرور الحالية',
                    controller: _currentPasswordController,
                    hidden: _hideCurrent,
                    onToggle: () {
                      setState(() => _hideCurrent = !_hideCurrent);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور الحالية';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  _passwordField(
                    label: 'كلمة المرور الجديدة',
                    controller: _newPasswordController,
                    hidden: _hideNew,
                    onToggle: () {
                      setState(() => _hideNew = !_hideNew);
                    },
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'يجب أن تكون 8 أحرف على الأقل';
                      }

                      if (value == _currentPasswordController.text) {
                        return 'اختر كلمة مرور مختلفة عن الحالية';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  _passwordField(
                    label: 'تأكيد كلمة المرور الجديدة',
                    controller: _confirmPasswordController,
                    hidden: _hideConfirm,
                    onToggle: () {
                      setState(() => _hideConfirm = !_hideConfirm);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى تأكيد كلمة المرور الجديدة';
                      }

                      if (value != _newPasswordController.text) {
                        return 'كلمتا المرور غير متطابقتين';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'حفظ كلمة المرور الجديدة',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
