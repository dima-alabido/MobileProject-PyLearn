import 'package:material_ui/material_ui.dart';

import 'content_repository.dart';

// Colors approximated from the team's screens
const pyBlue = Color(0xFF3989E8);
const pyNavy = Color(0xFF1D3354);
const pyBackground = Color(0xFFF8F9FD);
const pyBorder = Color(0xFFE3E8F0);
const pyGreen = Color(0xFF27A88A);
const pyPurple = Color(0xFF9370DB);

OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

ThemeData pyTheme() => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: pyBlue, primary: pyBlue),
      scaffoldBackgroundColor: pyBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: pyBackground,
        foregroundColor: pyNavy,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(Icons.arrow_back_ios),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: pyBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: _inputBorder(pyBorder),
        enabledBorder: _inputBorder(pyBorder),
        focusedBorder: _inputBorder(pyBlue),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(88, 52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: pyBlue,
        foregroundColor: Colors.white,
      ),
    );

/// Applies the Student 5 theme without changing the other screens.
class PyScope extends StatelessWidget {
  final Widget child;
  const PyScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Theme(data: pyTheme(), child: child);
}

class PyHeader extends StatelessWidget implements PreferredSizeWidget {
  const PyHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      centerTitle: false,
      backgroundColor: Colors.white,
      title: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [pyBlue, Color(0xFF1A62B0)],
              ),
            ),
            alignment: Alignment.center,
            child: const Text('</>',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('PyLearn',
                  style: TextStyle(
                      color: pyNavy,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              Text('تعلم لغة البايثون',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  final String text;
  const PageTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(text,
              style: const TextStyle(
                  color: pyNavy, fontSize: 26, fontWeight: FontWeight.bold)),
        ),
      );
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Runs a database action and shows any error. Returns true on success.
Future<bool> runAction(
    BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } on ContentException catch (e) {
    if (context.mounted) showMessage(context, e.message);
  } catch (e) {
    debugPrint('Database error: $e');
    if (context.mounted) showMessage(context, 'حدث خطأ، يرجى المحاولة مرة أخرى');
  }
  return false;
}

Future<bool> confirmDelete(BuildContext context, String message) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('تأكيد الحذف'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('حذف'),
        ),
      ],
    ),
  );
  return result ?? false;
}

String? requiredField(String? value) =>
    (value == null || value.trim().isEmpty) ? 'هذا الحقل مطلوب' : null;

/// Text field. Code fields (isCode) are written left to right.
class AppField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool isRequired;
  final bool isCode;
  final int lines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const AppField({
    super.key,
    required this.controller,
    required this.label,
    this.isRequired = true,
    this.isCode = false,
    this.lines = 1,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 5,
        keyboardType:
            keyboardType ?? (lines > 1 ? TextInputType.multiline : null),
        textDirection: isCode ? TextDirection.ltr : null,
        textAlign: isCode ? TextAlign.left : TextAlign.start,
        autocorrect: !isCode,
        enableSuggestions: !isCode,
        style: isCode ? const TextStyle(fontFamily: 'monospace') : null,
        decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
        validator: validator ?? (isRequired ? requiredField : null),
      ),
    );
  }
}

class AsyncList<T> extends StatelessWidget {
  final Future<List<T>> future;
  final String emptyText;
  final Widget Function(List<T> items) builder;

  const AsyncList({
    super.key,
    required this.future,
    required this.emptyText,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          debugPrint('Load error: ${snapshot.error}');
          return const Center(child: Text('تعذر تحميل البيانات'));
        }
        final items = snapshot.data ?? <T>[];
        if (items.isEmpty) return Center(child: Text(emptyText));
        return builder(items);
      },
    );
  }
}

class StatusChip extends StatelessWidget {
  final bool published;
  const StatusChip({super.key, required this.published});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: published ? const Color(0xFFE2F5EE) : const Color(0xFFFFF1D6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          published ? 'منشور' : 'مسودة',
          style: TextStyle(
            color: published ? pyGreen : const Color(0xFF9A6700),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}

class SearchBox extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  const SearchBox({super.key, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: TextField(
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: pyBlue),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onChanged: onChanged,
        ),
      );
}

/// Filter chips: null = all, true = published, false = drafts.
class StatusFilter extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?> onChanged;
  const StatusFilter({super.key, required this.value, required this.onChanged});

  Widget _chip(String label, bool? option) => ChoiceChip(
        label: Text(label),
        selected: value == option,
        onSelected: (_) => onChanged(option),
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFDCEBFB),
        checkmarkColor: pyBlue,
        labelStyle: TextStyle(
          color: value == option ? pyBlue : pyNavy,
          fontWeight: FontWeight.bold,
        ),
        side: BorderSide(color: value == option ? pyBlue : pyBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 8,
            children: [
              _chip('الكل', null),
              _chip('منشور', true),
              _chip('مسودة', false),
            ],
          ),
        ),
      );
}
