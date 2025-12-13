import 'package:flutter/material.dart';
import 'ride_model.dart';
import 'api_service.dart';

class AddRideScreen extends StatefulWidget {
  const AddRideScreen({super.key});

  @override
  State<AddRideScreen> createState() => _AddRideScreenState();
}

class _AddRideScreenState extends State<AddRideScreen> {
  final _nameController = TextEditingController();
  final _routeController = TextEditingController();
  final _priceController = TextEditingController();
  final _phoneController = TextEditingController();
  final _timeController = TextEditingController(); // To show selected time

  String selectedCategory = "Economy"; // Default vehicle type

  // Time Picker Logic
  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _timeController.text = picked.format(context);
      });
    }
  }

  void _submitData() async {
    if (_nameController.text.isEmpty || _routeController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all details")));
      return;
    }

    final newRide = Ride(
      name: _nameController.text,
      route: _routeController.text,
      time: _timeController.text.isEmpty ? TimeOfDay.now().format(context) : _timeController.text,
      price: _priceController.text,
      phone: _phoneController.text,
      category: selectedCategory, // Sends "Bike", "Economy", etc.
    );

    // Show loading UI
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Posting Ride...")));

    bool success = await ApiService.addRide(newRide);

    if (success && mounted) {
      Navigator.pop(context, true); // Close screen and refresh home
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to Connect to Server")));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if we are in Dark Mode to adjust text colors
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Offer a Ride", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Driver Details", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),

            // Name Field
            _buildTextField(controller: _nameController, label: "Full Name", icon: Icons.person_outline),
            const SizedBox(height: 15),

            // Phone Field
            _buildTextField(controller: _phoneController, label: "Phone Number", icon: Icons.phone_android, isNumber: true),
            const SizedBox(height: 25),

            Text("Ride Details", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),

            // Route Field
            _buildTextField(controller: _routeController, label: "Route (e.g. I-8 to Saddar)", icon: Icons.map_outlined),
            const SizedBox(height: 15),

            // Time Picker (Clickable)
            GestureDetector(
              onTap: _pickTime,
              child: AbsorbPointer(
                child: _buildTextField(controller: _timeController, label: "Departure Time", icon: Icons.access_time),
              ),
            ),
            const SizedBox(height: 15),

            // Vehicle Category Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategory,
                  isExpanded: true,
                  icon: Icon(Icons.keyboard_arrow_down, color: Theme.of(context).primaryColor),
                  items: ["Economy", "Comfort", "Bike"].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: [
                          Icon(
                              value == "Bike" ? Icons.two_wheeler : Icons.directions_car,
                              color: isDark ? Colors.white70 : Colors.grey[700],
                              size: 20
                          ),
                          const SizedBox(width: 10),
                          Text(value, style: TextStyle(color: textColor)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (newValue) => setState(() => selectedCategory = newValue!),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Price Field
            _buildTextField(controller: _priceController, label: "Price (PKR)", icon: Icons.attach_money, isNumber: true),

            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text("POST RIDE", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to keep code clean
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2)),
      ),
    );
  }
}