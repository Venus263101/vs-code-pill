import 'package:flutter/material.dart';

class AddUserScreen extends StatefulWidget {
  @override
  _AddUserScreenState createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {

  final nameController = TextEditingController();

  String assistanceType = "Independent";
  String usageArea = "Home";

  void saveUser() {
    if (nameController.text.isEmpty) return;

    Navigator.pop(context, nameController.text);
  }

  void goToFaceInstruction() {
    String message = assistanceType == "Independent"
        ? "Add your face"
        : "Add caretaker face";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Face Registration"),
        content: Text(
          "$message\n\n"
          "Look straight at the camera.\n"
          "Ensure good lighting.\n"
          "Keep face centered.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              saveUser(); // simulate success
            },
            child: Text("Done"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add User"),
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            // Name
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Name"),
            ),

            SizedBox(height: 20),

            // Assistance Type
            DropdownButtonFormField(
              value: assistanceType,
              items: ["Independent", "Caretaker"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  assistanceType = value!;
                });
              },
              decoration: InputDecoration(labelText: "Assistance Type"),
            ),

            SizedBox(height: 20),

            // Usage Area
            DropdownButtonFormField(
              value: usageArea,
              items: ["Home", "Hospital"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  usageArea = value!;
                });
              },
              decoration: InputDecoration(labelText: "Usage Area"),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              onPressed: goToFaceInstruction,
              child: Text("Proceed to Face Registration"),
            )
          ],
        ),
      ),
    );
  }
}