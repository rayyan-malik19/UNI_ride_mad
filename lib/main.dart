import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; // Free Maps
import 'package:latlong2/latlong.dart';      // Coordinates
import 'dart:async';                         // For the Timer

// --- ENSURE THESE FILES EXIST IN YOUR PROJECT FOLDER ---
import 'api_service.dart';
import 'ride_model.dart';
import 'add_ride_screen.dart';

void main() {
  runApp(const UniRidesApp());
}

// --- 1. THEME & ROOT SETUP ---
class UniRidesApp extends StatefulWidget {
  const UniRidesApp({super.key});

  @override
  State<UniRidesApp> createState() => _UniRidesAppState();
}

class _UniRidesAppState extends State<UniRidesApp> {
  ThemeMode _themeMode = ThemeMode.light; // Default Light

  void toggleTheme(bool isDark) {
    setState(() => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UNI Rides',
      debugShowCheckedModeBanner: false,

      // LIGHT THEME
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF0D47A1),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        cardColor: Colors.white,
        hintColor: Colors.grey[700],
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0D47A1), foregroundColor: Colors.white),
        textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.black87), bodyMedium: TextStyle(color: Colors.black87)),
      ),

      // DARK THEME
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1565C0),
        scaffoldBackgroundColor: const Color(0xFF0A1929),
        cardColor: const Color(0xFF102035),
        hintColor: Colors.grey[400],
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0A1929), foregroundColor: Colors.white),
        textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.white), bodyMedium: TextStyle(color: Colors.white70)),
        iconTheme: const IconThemeData(color: Colors.white70),
      ),

      themeMode: _themeMode,
      home: HomeScreen(onThemeChanged: toggleTheme, currentMode: _themeMode),
    );
  }
}

// --- 2. HOME SCREEN ---
class HomeScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final ThemeMode currentMode;

  const HomeScreen({super.key, required this.onThemeChanged, required this.currentMode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Ride> allRides = [];
  List<Ride> filteredRides = [];
  bool isLoading = true;
  String selectedCategory = "All";

  final MapController _mapController = MapController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // MOCK DATA FOR REQUESTS
  final List<Map<String, String>> _incomingRequests = [
    {"name": "Ali Khan", "route": "I-8 to Riphah", "price": "Rs 200", "avatar": "A"},
    {"name": "Sara Ahmed", "route": "F-10 to Blue Area", "price": "Rs 350", "avatar": "S"},
    {"name": "Bilal User", "route": "Saddar to Campus", "price": "Rs 150", "avatar": "B"},
  ];

  @override
  void initState() {
    super.initState();
    fetchRides();

    // TRIGGER FIRST POPUP AFTER 2 SECONDS
    Timer(const Duration(seconds: 2), () {
      if (mounted) _showSingleRequestPopup(0);
    });
  }

  void fetchRides() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getRides();
      setState(() {
        allRides = data;
        _applyFilter();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _applyFilter() {
    if (selectedCategory == "All") {
      filteredRides = List.from(allRides);
    } else {
      filteredRides = allRides.where((r) => r.category == selectedCategory).toList();
    }
  }

  void deleteRide(int id) async {
    await ApiService.deleteRide(id);
    fetchRides();
  }

  // --- 3. UPDATED POPUP LOGIC ---
  void _scheduleNextPopup(int nextIndex) {
    if (nextIndex >= _incomingRequests.length) return; // Stop if no more requests

    // Wait 7-10 Seconds before showing next
    Timer(const Duration(seconds: 8), () {
      if (mounted) {
        _showSingleRequestPopup(nextIndex);
      }
    });
  }

  void _showSingleRequestPopup(int index) {
    final request = _incomingRequests[index];
    final int remaining = _incomingRequests.length - (index + 1);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Request",
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 320,
              // Fixes Overflow: Min/Max height constraints
              constraints: const BoxConstraints(minHeight: 300, maxHeight: 600),
              margin: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [const BoxShadow(color: Colors.black45, blurRadius: 15, offset: Offset(-5, 5))],
              ),
              child: SingleChildScrollView( // Fixes Overflow: Scrollable content
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Fixes Overflow: Shrink wrap
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("New Request", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          if (remaining > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                              child: Text("+$remaining more", style: const TextStyle(color: Colors.white, fontSize: 12)),
                            )
                        ],
                      ),
                    ),

                    // CONTENT
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                            child: Text(request["avatar"]!, style: TextStyle(fontSize: 30, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 15),
                          Text(request["name"]!, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
                          const SizedBox(height: 5),
                          Text(request["route"]!, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Theme.of(context).hintColor)),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                            child: Text(request["price"]!, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                          ),
                        ],
                      ),
                    ),

                    // BUTTONS
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Row(
                        children: [
                          // DECLINE BUTTON
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context); // Close Current
                                _scheduleNextPopup(index + 1); // Wait then Show Next
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                side: const BorderSide(color: Colors.red),
                              ),
                              child: const Text("Decline", style: TextStyle(color: Colors.red)),
                            ),
                          ),
                          const SizedBox(width: 15),
                          // ACCEPT BUTTON
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context); // Close Current
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Accepted ${request['name']}")));
                                _scheduleNextPopup(index + 1); // Wait then Show Next
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: const Text("Accept", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack)),
          child: child,
        );
      },
    );
  }

  void _openSearchDialog() {
    Color inputFill = Theme.of(context).brightness == Brightness.dark ? Colors.black26 : Colors.grey[200]!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text("Where to?", style: Theme.of(context).textTheme.titleLarge),
        content: TextField(
          autofocus: true,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: "Enter destination...",
            hintStyle: TextStyle(color: Theme.of(context).hintColor),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            filled: true,
            fillColor: inputFill,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white),
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Searching..."))); },
            child: const Text("Search"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              accountName: const Text("Student User", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              accountEmail: const Text("student@riphah.edu.pk", style: TextStyle(color: Colors.white70)),
              currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, size: 40, color: Colors.grey)),
            ),
            ListTile(leading: Icon(Icons.person, color: Theme.of(context).iconTheme.color), title: Text("Profile", style: Theme.of(context).textTheme.bodyLarge), onTap: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Opening Profile..."))); }),
            ListTile(leading: Icon(Icons.settings, color: Theme.of(context).iconTheme.color), title: Text("App Settings", style: Theme.of(context).textTheme.bodyLarge), onTap: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Opening Settings..."))); }),
            const Divider(),
            SwitchListTile(title: Text("Dark Mode", style: Theme.of(context).textTheme.bodyLarge), secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Theme.of(context).iconTheme.color), value: widget.currentMode == ThemeMode.dark, onChanged: (val) => widget.onThemeChanged(val)),
            const Spacer(),
            Container(padding: const EdgeInsets.all(20), child: Column(children: [Text("UNI Rides v1.0", style: TextStyle(color: Theme.of(context).hintColor)), const SizedBox(height: 5), Text("Project by Siyab ", style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color))])),
          ],
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: const LatLng(33.6844, 73.0479), initialZoom: 13.5),
            children: [
              TileLayer(
                urlTemplate: isDark ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png' : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.uni.rides',
              ),
              MarkerLayer(markers: [const Marker(point: LatLng(33.6450, 72.9698), width: 50, height: 50, child: Icon(Icons.location_pin, color: Colors.redAccent, size: 45))]),
            ],
          ),
          Positioned(
            top: 50, left: 20, right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(onTap: () => _scaffoldKey.currentState?.openDrawer(), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle, boxShadow: [const BoxShadow(blurRadius: 5, color: Colors.black26)]), child: Icon(Icons.menu, color: Theme.of(context).iconTheme.color))),
                Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8), decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(20), boxShadow: [const BoxShadow(blurRadius: 5, color: Colors.black26)]), child: const Text("UNI Rides", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          Positioned(
            top: 110, left: 20, right: 20,
            child: GestureDetector(
              onTap: _openSearchDialog,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [const BoxShadow(blurRadius: 10, color: Colors.black12)]),
                child: Row(children: [Icon(Icons.search, color: Theme.of(context).hintColor), const SizedBox(width: 10), Text("Where to?", style: TextStyle(color: Theme.of(context).hintColor, fontSize: 16))]),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.40, minChildSize: 0.30, maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [const BoxShadow(color: Colors.black26, blurRadius: 20)]),
                child: Column(
                  children: [
                    Center(child: Container(margin: const EdgeInsets.symmetric(vertical: 15), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(10)))),
                    SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [_buildChip("All"), const SizedBox(width: 10), _buildChip("Economy"), const SizedBox(width: 10), _buildChip("Comfort"), const SizedBox(width: 10), _buildChip("Bike")])),
                    const Divider(height: 20),
                    Expanded(
                      child: isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filteredRides.isEmpty
                          ? Center(child: Text("No rides available", style: TextStyle(color: Theme.of(context).hintColor)))
                          : ListView.builder(
                        controller: scrollController,
                        itemCount: filteredRides.length,
                        itemBuilder: (context, index) {
                          final ride = filteredRides[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.withOpacity(0.1))),
                            child: ListTile(
                              leading: CircleAvatar(backgroundColor: ride.category == "Bike" ? Colors.green.withOpacity(0.2) : Colors.blue.withOpacity(0.2), child: Icon(ride.category == "Bike" ? Icons.two_wheeler : Icons.directions_car, color: ride.category == "Bike" ? Colors.green : Colors.blue)),
                              title: Text(ride.route, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
                              subtitle: Text("${ride.category} • ${ride.time}", style: TextStyle(color: Theme.of(context).hintColor)),
                              trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text("Rs ${ride.price}", style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)), GestureDetector(onTap: () => deleteRide(ride.id!), child: const Icon(Icons.cancel, color: Colors.redAccent, size: 20))]),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            bottom: 20, right: 20,
            child: FloatingActionButton.extended(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white, onPressed: () async { final result = await Navigator.push(context, MaterialPageRoute(builder: (c) => const AddRideScreen())); if (result == true) fetchRides(); }, icon: const Icon(Icons.add), label: const Text("Offer Ride")),
          )
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    bool isSelected = selectedCategory == label;
    return GestureDetector(
      onTap: () { setState(() { selectedCategory = label; _applyFilter(); }); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(color: isSelected ? Theme.of(context).primaryColor : Colors.transparent, borderRadius: BorderRadius.circular(20), border: Border.all(color: isSelected ? Colors.transparent : Colors.grey)),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Theme.of(context).hintColor, fontWeight: FontWeight.bold)),
      ),
    );
  }
}