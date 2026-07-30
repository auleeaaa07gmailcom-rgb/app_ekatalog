import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

  void _showUserForm(BuildContext context, [UserModel? user]) {
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final usernameController = TextEditingController(text: user?.username ?? '');
    final passwordController = TextEditingController(text: user?.password ?? '');
    UserRole selectedRole = user?.role ?? UserRole.user;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (sctx, setState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                  left: 20,
                  right: 20,
                  top: 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Text(
                        user == null ? "Tambah User" : "Edit User",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Lengkap")),
                      TextField(
                        controller: usernameController, 
                        decoration: const InputDecoration(labelText: "Username"),
                        enabled: user == null, // Username cannot be changed
                      ),
                      TextField(controller: passwordController, decoration: const InputDecoration(labelText: "Password")),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<UserRole>(
                        initialValue: selectedRole,
                        decoration: const InputDecoration(labelText: "Role"),
                        items: UserRole.values.map((role) {
                          return DropdownMenuItem(
                            value: role,
                            child: Text(role.toString().split('.').last.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => selectedRole = val);
                        },
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (nameController.text.isEmpty || usernameController.text.isEmpty || passwordController.text.isEmpty) return;
                            
                            final newUser = UserModel(
                              id: user?.id ?? DateTime.now().toString(),
                              username: usernameController.text,
                              password: passwordController.text,
                              fullName: nameController.text,
                              role: selectedRole,
                            );
                            
                            final auth = Provider.of<AuthProvider>(context, listen: false);
                            if (user == null) {
                              auth.addUser(newUser);
                            } else {
                              auth.updateUser(newUser);
                            }
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32), 
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text("Simpan Data", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final currentAdmin = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Manajemen Pengguna")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUserForm(context),
        backgroundColor: const Color(0xFF2E7D32),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView.builder(
            itemCount: auth.allUsers.length,
            itemBuilder: (ctx, i) {
              final user = auth.allUsers[i];
              final bool isSelf = user.id == currentAdmin?.id;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  leading: CircleAvatar(
                    backgroundColor: isSelf ? Colors.orange : const Color(0xFF2E7D32),
                    child: Text(user.fullName[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(
                    user.fullName + (isSelf ? " (Anda)" : ""),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("User: ${user.username} | Role: ${user.role.toString().split('.').last.toUpperCase()}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showUserForm(context, user),
                      ),
                      if (!isSelf)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (dctx) => AlertDialog(
                                title: const Text("Hapus Pengguna"),
                                content: Text("Yakin ingin menghapus ${user.fullName}?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(dctx), child: const Text("Batal")),
                                  ElevatedButton(
                                    onPressed: () {
                                      auth.deleteUser(user.id);
                                      Navigator.pop(dctx);
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                    child: const Text("Hapus"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
