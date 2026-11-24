import 'package:flutter/material.dart';
import 'api_service.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  State<ManageUserPage> createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  List _allUsers = [];
  bool _isLoading = true;
  String _selectedFilter = 'all'; 

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final res = await ApiService.getAllUsers();
    if (res['success'] == true && mounted) {
      setState(() {
        _allUsers = res['users'] ?? [];
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  List get _filteredUsers {
    if (_selectedFilter == 'all') return _allUsers;
    return _allUsers
        .where((u) => u['role'].toString().toLowerCase() == _selectedFilter)
        .toList();
  }

  void _confirmDeleteUser(dynamic user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Remove User?",
          style: TextStyle(color: darkRed, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure you want to permanently remove ${user['name']} (${user['role']})?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await ApiService.deleteUser(user['id']);
              if (res['success'] == true) {
                _loadUsers();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${user['name']} removed successfully!")),
                  );
                }
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] ?? "Failed to remove user")),
                );
              }
            },
            child: const Text("Remove"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final users = _filteredUsers;

    return Scaffold(
      backgroundColor: lightGreyBg,
      appBar: AppBar(
        title: const Text(
          "Manage Users",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: darkRed,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _filterChip("All (${_allUsers.length})", 'all'),
                _filterChip("Drivers", 'driver'),
                _filterChip("Students", 'student'),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: darkRed))
                : users.isEmpty
                    ? const Center(
                        child: Text(
                          "No users found in this category.",
                          style: TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                      )
                    : RefreshIndicator(
                        color: darkRed,
                        onRefresh: _loadUsers,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            final isDriver =
                                user['role'].toString().toLowerCase() == 'driver';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isDriver
                                      ? darkRed.withOpacity(0.12)
                                      : Colors.blue.withOpacity(0.12),
                                  child: Icon(
                                    isDriver
                                        ? Icons.directions_bus_rounded
                                        : Icons.school_rounded,
                                    color: isDriver ? darkRed : Colors.blue[800],
                                  ),
                                ),
                                title: Text(
                                  user['name'] ?? 'Unknown',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user['email'] ?? '',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isDriver
                                            ? darkRed.withOpacity(0.1)
                                            : Colors.blue.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        isDriver ? "DRIVER" : "STUDENT",
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isDriver
                                              ? darkRed
                                              : Colors.blue[800],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_forever_rounded,
                                    color: Colors.red,
                                    size: 26,
                                  ),
                                  onPressed: () => _confirmDeleteUser(user),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      selectedColor: darkRed,
      backgroundColor: lightGreyBg,
      onSelected: (_) {
        setState(() => _selectedFilter = value);
      },
    );
  }
}