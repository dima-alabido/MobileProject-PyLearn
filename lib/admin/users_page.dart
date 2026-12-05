import 'package:material_ui/material_ui.dart';

const Color _blue = Color(0xFF3989E8);
const Color _navy = Color(0xFF1D3557);
const Color _teal = Color(0xFF27A88A);
const Color _background = Color(0xFFF7F9FC);
const Color _red = Color(0xFFD45B55);

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'الكل';
  String _sortOrder = 'أ-ي';

  final List<ManagedUser> _allUsers = [
    ManagedUser('1', 'سارة أحمد', 'sara@example.com', true),
    ManagedUser('2', 'محمد علي', 'mohammed@example.com', true),
    ManagedUser('3', 'نورة خالد', 'noura@example.com', false),
    ManagedUser('4', 'فاطمة عبدالله', 'fatimah@example.com', true),
    ManagedUser('5', 'عبدالرحمن سالم', 'abdulrahman@example.com', true),
    ManagedUser('6', 'ريم محمد', 'reem@example.com', false),
    ManagedUser('7', 'لينا يوسف', 'lina@example.com', true),
    ManagedUser('8', 'خالد حسن', 'khalid@example.com', true),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ManagedUser> get _filteredUsers {
    final query = _searchController.text.trim().toLowerCase();

    final users = _allUsers.where((user) {
      final matchesSearch = user.name.toLowerCase().contains(query);

      final matchesFilter =
          _selectedFilter == 'الكل' ||
          (_selectedFilter == 'نشط' && user.active) ||
          (_selectedFilter == 'غير نشط' && !user.active);

      return matchesSearch && matchesFilter;
    }).toList();

    users.sort((a, b) {
      return _sortOrder == 'أ-ي'
          ? a.name.compareTo(b.name)
          : b.name.compareTo(a.name);
    });

    return users;
  }

  Future<void> _confirmDelete(ManagedUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text(
              'حذف المستخدم',
              style: TextStyle(
                color: _navy,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            content: Text(
              'هل أنت متأكد من حذف المستخدم "${user.name}"؟',
              style: const TextStyle(color: Color(0xFF647187), fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text(
                  'إلغاء',
                  style: TextStyle(color: _navy, fontWeight: FontWeight.w600),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('حذف'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _allUsers.removeWhere((item) => item.id == user.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حذف المستخدم ${user.name}'),
          backgroundColor: _navy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = _filteredUsers;

    return Container(
      color: _background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إدارة المستخدمين',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: _navy,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            _buildSearchField(),

            const SizedBox(height: 12),

            _buildFilters(),

            const SizedBox(height: 14),

            // Blue user icon and total matching results.
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_alt_rounded, color: _blue, size: 21),
                  const SizedBox(width: 7),
                  Text(
                    '${users.length}',
                    style: const TextStyle(
                      color: _blue,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Expanded(child: _buildUsersTable(users)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        hintText: 'ابحث بالاسم',
        hintStyle: const TextStyle(color: Color(0xFF9AA5B5), fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: _blue),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE4EAF2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE4EAF2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _blue),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final filter in ['الكل', 'نشط', 'غير نشط'])
          ChoiceChip(
            label: Text(filter),
            selected: _selectedFilter == filter,
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
            selectedColor: const Color(0xFFDCEBFC),
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: _selectedFilter == filter ? _blue : _navy,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: _selectedFilter == filter
                  ? _blue
                  : const Color(0xFFE4EAF2),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),

        // Name sorting dropdown.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE4EAF2)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _sortOrder,
              icon: const Icon(Icons.sort_rounded, color: _navy, size: 18),
              style: const TextStyle(
                color: _navy,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              items: const [
                DropdownMenuItem(value: 'أ-ي', child: Text('الاسم: أ - ي')),
                DropdownMenuItem(value: 'ي-أ', child: Text('الاسم: ي - أ')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _sortOrder = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTable(List<ManagedUser> users) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4EAF2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildTableHeader(),
          const Divider(height: 1, color: Color(0xFFE8EDF4)),
          Expanded(
            child: users.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد نتائج',
                      style: TextStyle(color: Color(0xFF788398), fontSize: 14),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return SizedBox(
                        height: 66,
                        child: _buildUserRow(users[index]),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 12,
                        endIndent: 12,
                        color: Color(0xFFF0F3F7),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      height: 48,
      color: const Color(0xFFF7F9FC),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: const Row(
        children: [
          // Name on the right.
          Expanded(
            flex: 4,
            child: Text(
              'الاسم',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _navy,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(width: 8),

          // Email in the middle.
          Expanded(
            flex: 5,
            child: Text(
              'البريد الإلكتروني',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _navy,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Status on the left.
          SizedBox(
            width: 70,
            child: Text(
              'الحالة',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _navy,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Space for the delete button.
          SizedBox(width: 34),
        ],
      ),
    );
  }

  Widget _buildUserRow(ManagedUser user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // Avatar and name on the right.
          Expanded(
            flex: 4,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFDCEBFC),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0] : '?',
                    style: const TextStyle(
                      color: _blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    user.name,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Email in the middle.
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                user.email,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF647187), fontSize: 10),
              ),
            ),
          ),

          // Status on the left.
          SizedBox(
            width: 70,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                decoration: BoxDecoration(
                  color: user.active
                      ? const Color(0xFFE1F5EC)
                      : const Color(0xFFFDE9E7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  user.active ? 'نشط' : 'غير نشط',
                  style: TextStyle(
                    color: user.active ? _teal : _red,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // Delete button on the far left.
          SizedBox(
            width: 34,
            child: IconButton(
              onPressed: () => _confirmDelete(user),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: _red,
                size: 20,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 36),
              tooltip: 'حذف المستخدم',
            ),
          ),
        ],
      ),
    );
  }
}

class ManagedUser {
  final String id;
  final String name;
  final String email;
  final bool active;

  const ManagedUser(this.id, this.name, this.email, this.active);
}
