import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'add_prescription.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;

  const DashboardScreen({super.key, required this.userName});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> prescriptions = [];

  @override
  void initState() {
    super.initState();
    loadPrescriptions();
  }

  // ================= LOAD =================
  void loadPrescriptions() {
    final data =
        StorageService.getUserPrescriptions(widget.userName);

    prescriptions = List<Map<String, dynamic>>.from(data.map((item) => Map<String,dynamic>.from(item)),);

    setState(() {});
  }

  // ================= SAVE =================
  void savePrescriptions() {
    StorageService.saveUserPrescriptions(
        widget.userName, prescriptions);
  }

  // ================= ICON =================
  Icon getIcon(String type) {
    if (type == "Pill") {
      return Icon(Icons.medication, color: Colors.blue);
    } else if (type == "Syrup") {
      return Icon(Icons.local_drink, color: Colors.orange);
    } else {
      return Icon(Icons.remove_red_eye, color: Colors.green);
    }
  }

  // ================= ADD =================
  Future addPrescription() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPrescriptionScreen(
          usedPillMedicines: prescriptions
              .where((p) => p["type"] == "Pill")
              .map<String>((p) => p["medicine"])
              .toList(),
        ),
      ),
    );

    if (result != null) {
      setState(() {
        prescriptions.add(result);
      });

      savePrescriptions();
    }
  }

  // ================= EDIT =================
  Future editPrescription(int index) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPrescriptionScreen(
          usedPillMedicines: [],
          existingData: prescriptions[index],
        ),
      ),
    );

    if (updated != null) {
      setState(() {
        prescriptions[index] = updated;
      });

      savePrescriptions();
    }
  }

  // ================= DELETE =================
  void deletePrescription(int index) {
    setState(() {
      prescriptions.removeAt(index);
    });

    savePrescriptions();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.userName}'s Dashboard"),
      ),

      body: prescriptions.isEmpty
          ? Center(child: Text("No prescriptions added"))
          : ListView.builder(
              itemCount: prescriptions.length,
              itemBuilder: (context, index) {
                final p = prescriptions[index];

                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    leading: getIcon(p["type"]),

                    title: Text(p["medicine"] ?? ""),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text("Type: ${p["type"]}"),
                        Text("Dosage: ${p["dosage"]} / day"),
                        Text("Duration: ${p["duration"]} days"),

                        if (p["type"] == "Syrup")
                          Text("Quantity: ${p["syrupQty"]} ml"),

                        if (p["type"] == "Eye Drops")
                          Text(
                              "Left: ${p["leftEye"]} | Right: ${p["rightEye"]} drops"),

                        if (p["type"] != "Eye Drops")
                          Text("Instruction: ${p["instruction"]}"),
                      ],
                    ),

                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == "edit") {
                          editPrescription(index);
                        } else if (value == "delete") {
                          deletePrescription(index);
                        }
                      },
                      itemBuilder: (context) =>[
                        PopupMenuItem<String>(
                            value: "edit", child: Text("Edit")),
                        PopupMenuItem<String>(
                            value: "delete", child: Text("Delete")),
                      ],
                    ),

                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Delete"),
                          content: Text(
                              "Are you sure you want to delete?"),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context),
                                child: Text("Cancel")),
                            TextButton(
                              onPressed: () {
                                deletePrescription(index);
                                Navigator.pop(context);
                              },
                              child: Text("Delete"),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: addPrescription,
        child: Icon(Icons.add),
      ),
    );
  }
}