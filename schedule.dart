import 'package:flutter/material.dart';

class Schedule extends StatefulWidget {
  const Schedule({super.key});

  @override
  State<Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends State<Schedule> {
  final TextEditingController nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  DateTime currentDate = DateTime.now();
  String? _selectedTime;

  // 1. This list stores your "Previous" schedules
  List<Map<String, String>> savedSchedules = [];

  void _addNewSchedule() {
    if (_formKey.currentState!.validate() && _selectedTime != null) {
      setState(() {
        // Add current data to the history list
        savedSchedules.add({
          'name': nameController.text,
          'date': "${currentDate.day}/${currentDate.month}/${currentDate.year}",
          'time': _selectedTime!,
        });

        // 2. CLEAR the inputs for the "New" one
        nameController.clear();
        currentDate = DateTime.now();
        _selectedTime = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Schedule Added to History!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter Name and Time"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Schedule Builder"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- THE NEW (ACTIVE) WALLPAPER PREVIEW ---
                    const Text("Current New Schedule", style: TextStyle(fontWeight: FontWeight.bold)),
                    _buildWallpaper(
                      name: nameController.text.isEmpty ? "NEW USER" : nameController.text,
                      date: "${currentDate.day}/${currentDate.month}/${currentDate.year}",
                      time: _selectedTime ?? "Set Time",
                      color: Colors.blueAccent,
                    ),

                    const SizedBox(height: 20),
                    _buildInputControls(),

                    const SizedBox(height: 30),

                    // --- THE PREVIOUS SCHEDULES SECTION ---
                    if (savedSchedules.isNotEmpty) ...[
                      const Divider(thickness: 2),
                      const Text("Previous Schedules", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 10),
                      // Loop through the list to show old ones
                      ...savedSchedules.map((data) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildWallpaper(
                          name: data['name']!,
                          date: data['date']!,
                          time: data['time']!,
                          color: Colors.grey.shade700,
                          height: 120, // Smaller for history
                        ),
                      )).toList(),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 3. THE FIXED BOTTOM BUTTON
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: _addNewSchedule,
                icon: const Icon(Icons.add_task),
                label: const Text("ADD NEW SCHEDULE", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- REUSABLE WALLPAPER WIDGET ---
  Widget _buildWallpaper({required String name, required String date, required String time, required Color color, double height = 200}) {
    return Card(
      elevation: 5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset("assets/images/fist.jpg", height: height, width: double.infinity, fit: BoxFit.cover),
          Container(height: height, width: double.infinity, color: color.withOpacity(0.5)),
          Column(
            children: [
              Text(name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text(date, style: const TextStyle(color: Colors.white70)),
              Text(time, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputControls() {
    return Column(
      children: [
        TextFormField(
          controller: nameController,
          onChanged: (v) => setState(() {}), // Refresh preview while typing
          decoration: const InputDecoration(labelText: "Name", prefixIcon: Icon(Icons.person)),
        ),
        Row(
          children: [
            TextButton.icon(onPressed: () => _selectDate(context), icon: const Icon(Icons.event), label: const Text("Date")),
            TextButton.icon(onPressed: _showTime, icon: const Icon(Icons.schedule), label: const Text("Time")),
          ],
        )
      ],
    );
  }

  // (Include your existing _selectDate and _showTime methods here)
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(context: context, initialDate: currentDate, firstDate: DateTime(2023), lastDate: DateTime(2050));
    if (pickedDate != null) setState(() => currentDate = pickedDate);
  }
  Future<void> _showTime() async {
    final TimeOfDay? result = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (result != null) setState(() => _selectedTime = result.format(context));
  }
}