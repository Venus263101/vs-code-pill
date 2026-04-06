import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddPrescriptionScreen extends StatefulWidget {
  final List<String> usedPillMedicines;
  final Map<String, dynamic>? existingData;

  const AddPrescriptionScreen({
    super.key,
    required this.usedPillMedicines,
    this.existingData,
  });

  @override
  State<AddPrescriptionScreen> createState() =>
      _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  String type = "Pill";
  String? medicineName;
  int dosage = 1;
  List<TimeOfDay> timings = [];
  String instruction = "After food";
  int? duration;

  String syrupQty = "";
  String leftEye = "";
  String rightEye = "";

  final List<String> allPills = ["Paracetamol", "Vitamin D", "Dolo"];

  List<String> get availablePills {
    if (widget.existingData != null) return allPills;

    return allPills
        .where((med) => !widget.usedPillMedicines.contains(med))
        .toList();
  }

  @override
  void initState() {
    super.initState();

    if (widget.existingData != null) {
      final data = widget.existingData!;

      type = data["type"];
      medicineName = data["medicine"];
      dosage = data["dosage"];
      duration = data["duration"] is int ? data["duration"] : null;
      instruction = data["instruction"] ?? "After food";

      syrupQty = data["syrupQty"] ?? "";
      leftEye = data["leftEye"] ?? "";
      rightEye = data["rightEye"] ?? "";

      timings = (data["timings"] as List).map<TimeOfDay>((t) {
        if (t is TimeOfDay) return t;
        return TimeOfDay(hour: t["hour"], minute: t["minute"]);
      }).toList();
    } else {
      updateTimings();
    }
  }

  void updateTimings() {
    timings = List.generate(dosage, (_) => TimeOfDay.now());
  }

  Future pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: timings[index],
    );

    if (picked != null) {
      setState(() => timings[index] = picked);
    }
  }

  void savePrescription() {
    if (medicineName == null ||
        medicineName!.isEmpty ||
        duration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    Navigator.pop(context, {
      "type": type,
      "medicine": medicineName,
      "dosage": dosage,
      "timings": timings
          .map((t) => {"hour": t.hour, "minute": t.minute})
          .toList(),
      "duration": duration,
      "instruction": instruction,
      "syrupQty": syrupQty,
      "leftEye": leftEye,
      "rightEye": rightEye,
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isPillLimitReached =
        type == "Pill" &&
        availablePills.isEmpty &&
        widget.existingData == null;

    return Scaffold(
      appBar: AppBar(title: Text("Add / Edit Prescription")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            // TYPE
            DropdownButtonFormField<String>(
              value: type,
              items: ["Pill", "Syrup", "Eye Drops"]
                  .map<DropdownMenuItem<String>>(
                    (e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() {
                  type = val!;
                  medicineName = null;
                });
              },
              decoration: InputDecoration(labelText: "Type"),
            ),

            SizedBox(height: 15),

            // MEDICINE
            if (type == "Pill")
              DropdownButtonFormField<String>(
                value: medicineName,
                items: isPillLimitReached
                    ? []
                    : availablePills
                        .map<DropdownMenuItem<String>>(
                          (e) => DropdownMenuItem<String>(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                onChanged: isPillLimitReached
                    ? null
                    : (val) {
                        setState(() => medicineName = val!);

                        String msg = "";
                        if (val == "Paracetamol") {
                          msg = "Put in Compartment 1";
                        } else if (val == "Vitamin D") {
                          msg = "Put in Compartment 2";
                        } else {
                          msg = "Put in Compartment 3";
                        }

                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text("Instruction"),
                            content: Text(msg),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text("OK"),
                              )
                            ],
                          ),
                        );
                      },
                decoration: InputDecoration(
                  labelText: "Medicine",
                  helperText: isPillLimitReached
                      ? "Max 3 pill prescriptions reached"
                      : null,
                ),
              )
            else
              TextFormField(
                initialValue: medicineName ?? "",
                decoration: InputDecoration(labelText: "Medicine Name"),
                onChanged: (val) => medicineName = val,
              ),

            SizedBox(height: 15),

            // SYRUP
            if (type == "Syrup")
              TextFormField(
                initialValue: syrupQty,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: "Dosage (ml)"),
                onChanged: (val) => syrupQty = val,
              ),

            // EYE DROPS
            if (type == "Eye Drops") ...[
              TextFormField(
                initialValue: leftEye,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration:
                    InputDecoration(labelText: "Left Eye Drops"),
                onChanged: (val) => leftEye = val,
              ),
              TextFormField(
                initialValue: rightEye,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration:
                    InputDecoration(labelText: "Right Eye Drops"),
                onChanged: (val) => rightEye = val,
              ),
            ],

            SizedBox(height: 15),

            // DOSAGE
            DropdownButtonFormField<int>(
              value: dosage,
              items: [1, 2, 3, 4]
                  .map<DropdownMenuItem<int>>(
                    (e) => DropdownMenuItem<int>(
                      value: e,
                      child: Text("$e"),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() {
                  dosage = val!;
                  updateTimings();
                });
              },
              decoration: InputDecoration(labelText: "Dosage/day"),
            ),

            SizedBox(height: 15),

            // TIMINGS
            Column(
              children: List.generate(dosage, (index) {
                return ListTile(
                  title: Text("Time ${index + 1}"),
                  trailing: Text(timings[index].format(context)),
                  onTap: () => pickTime(index),
                );
              }),
            ),

            SizedBox(height: 15),

            // DURATION (NO DEFAULT)
            TextFormField(
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration:
                  InputDecoration(labelText: "Duration (days)"),
              onChanged: (val) {
                duration = int.tryParse(val);
              },
            ),

            SizedBox(height: 15),

            // FOOD
            if (type != "Eye Drops")
              DropdownButtonFormField<String>(
                value: instruction,
                items: ["Before food", "After food", "With food"]
                    .map<DropdownMenuItem<String>>(
                      (e) => DropdownMenuItem<String>(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    setState(() => instruction = val!),
                decoration:
                    InputDecoration(labelText: "Food Instruction"),
              ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: savePrescription,
              child: Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}