
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, Object?> user;

  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  final DatabaseHelper _database = DatabaseHelper.instance;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.user['name']?.toString() ?? '',
    );

    _emailController = TextEditingController(
      text: widget.user['email']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = widget.user['id'];

    if (userId is! int) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر العثور على بيانات المستخدم')),
      );
      return;
    }

    final updatedName = _nameController.text.trim();
    final updatedEmail = _emailController.text.trim().toLowerCase();

    setState(() {
      _isSaving = true;
    });

    try {
      final rowsUpdated = await _database.updateUser(
        id: userId,
        name: updatedName,
        email: updatedEmail,
      );

      if (!mounted) return;

      if (rowsUpdated == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لم يتم العثور على المستخدم')),
        );
        return;
      }

      final updatedUser = Map<String, Object?>.from(widget.user);

      updatedUser['name'] = updatedName;
      updatedUser['email'] = updatedEmail;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث الملف الشخصي بنجاح')),
      );

      Navigator.pop(context, updatedUser);
    } on DatabaseException catch (e) {
      if (!mounted) return;

      final message = e.isUniqueConstraintError()
          ? 'هذا البريد الإلكتروني مستخدم بالفعل'
          : 'حدث خطأ أثناء تحديث البيانات';

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('حدث خطأ غير متوقع')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const blue = Color(0xFF3989E8);
    final isDark = theme.brightness == Brightness.dark;

    final fieldFill = colors.surfaceContainerHighest;
    final borderColor = colors.outlineVariant;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'تعديل الملف الشخصي',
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
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: colors.primaryContainer,
                    child: const Icon(
                      Icons.person,
                      size: 55,
                      color: blue,
                    ),
                  ),
                  const SizedBox(height: 30),

                  Text(
                    'المعلومات الشخصية',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: colors.onSurface),
                    cursorColor: colors.primary,
                    decoration: InputDecoration(
                      labelText: 'الاسم الكامل',
                      labelStyle: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: blue,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: blue,
                          width: 1.7,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال الاسم';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: colors.onSurface),
                    cursorColor: colors.primary,
                    decoration: InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      labelStyle: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: blue,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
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

                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                          .hasMatch(value.trim())) {
                        return 'البريد الإلكتروني غير صحيح';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            isDark ? colors.surfaceContainerHighest : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'حفظ التغييرات',
                              style: TextStyle(
                                fontSize: 17,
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
