import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'add_user.dart';
import 'dashboard.dart';

class UserSelectionScreen extends StatefulWidget {
  const UserSelectionScreen({super.key});

  @override
  _UserSelectionScreenState createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {

  List<String> users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // 🔹 LOAD USERS FROM HIVE
  void loadUsers() {
    users = StorageService.getUsers();
    setState(() {});
  }

  // 🔹 SAVE USERS
  void saveUsers() {
    StorageService.saveUsers(users);
  }

  // 🔹 DELETE USER
  void deleteUser(int index) {
    setState(() {
      users.removeAt(index);
      saveUsers();
    });
  }

  // 🔹 CONFIRM DELETE
  void confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete User"),
        content: Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(
            onPressed: () {
              deleteUser(index);
              Navigator.pop(context);
            },
            child: Text("Yes"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("No"),
          ),
        ],
      ),
    );
  }

  // 🔹 ADD USER NAVIGATION
  void goToAddUser() async {
    final newUser = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddUserScreen()),
    );

    if (newUser != null && newUser.isNotEmpty) {
      setState(() {
        users.add(newUser);
        saveUsers();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select User"),
        centerTitle: true,
      ),

      body: users.isEmpty
          ? Center(
              child: Text(
                "No users yet\nTap + to add",
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(
                      users[index],
                      style: TextStyle(fontSize: 18),
                    ),

                    // 🔹 OPEN DASHBOARD
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DashboardScreen(userName: users[index]),
                        ),
                      ).then((_) {
                        loadUsers(); // refresh after returning
                      });
                    },

                    // 🔹 DELETE USER
                    onLongPress: () => confirmDelete(index),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: goToAddUser,
        child: Icon(Icons.add),
      ),
    );
  }
}