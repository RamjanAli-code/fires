import 'package:flutter/material.dart';
import 'api_service.dart';
import 'driver_map_page.dart';
import 'manage_user_page.dart';
import 'login_page.dart';

class AdminHome extends StatefulWidget {
  final String adminName;
  final String adminEmail;

  const AdminHome({
    super.key,
    this.adminName = "System Administrator",
    this.adminEmail = "admin@uftb.ac.bd",
  });

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  int _currentIndex = 0;
  bool _isLoading = true;

  List _drivers = [];
  List _routes = [];
  List _buses = [];

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    setState(() => _isLoading = true);
    final res = await ApiService.getAdminOverview();
    if (res['success'] == true && mounted) {
      setState(() {
        _drivers = res['drivers'] ?? [];
        _routes = res['routes'] ?? [];
        _buses = res['buses'] ?? [];
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreyBg,
      drawer: _buildAdminDrawer(context),
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: darkRed,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadAdminData,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: darkRed))
            : RefreshIndicator(
                color: darkRed,
                onRefresh: _loadAdminData,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [darkRed, Color(0xFFB71C1C)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: darkRed.withOpacity(0.25),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.admin_panel_settings_rounded,
                                      size: 42,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    widget.adminName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.adminEmail,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _statBadge("Buses", "${_buses.length}"),
                                      _statBadge("Drivers", "${_drivers.length}"),
                                      _statBadge("Routes", "${_routes.length}"),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            buildCard(
                              context,
                              title: "Create New Route",
                              subtitle: "Enter place names to auto-generate route coordinates",
                              icon: Icons.alt_route_rounded,
                              onTap: () => _showCreateRouteDialog(context),
                            ),
                            const SizedBox(height: 14),
                            buildCard(
                              context,
                              title: "Add Bus & Assign Driver",
                              subtitle: "Register a bus and link driver & route",
                              icon: Icons.directions_bus_filled_rounded,
                              onTap: () => _showAssignBusDialog(context),
                            ),
                            const SizedBox(height: 14),
                            buildCard(
                              context,
                              title: "Manage Users",
                              subtitle: "Add, edit or remove students & drivers",
                              icon: Icons.people_alt_rounded,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ManageUserPage()),
                                );
                              },
                            ),
                            const SizedBox(height: 14),

                            buildCard(
                              context,
                              title: "View Live Buses",
                              subtitle: "Monitor live bus locations on map",
                              icon: Icons.map_rounded,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const DriverMapPage()),
                                );
                              },
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              "Assigned Buses & Drivers",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (_buses.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Text(
                                  "No buses assigned yet. Click 'Add Bus & Assign Driver' above.",
                                  style: TextStyle(color: Colors.black54, fontSize: 13),
                                ),
                              )
                            else
                              ..._buses.map((bus) => Card(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: darkRed.withOpacity(0.1),
                                        child: const Icon(Icons.directions_bus, color: darkRed),
                                      ),
                                      title: Text(
                                        "${bus['bus_number']} (${bus['plate_number']})",
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      subtitle: Text(
                                        "Driver: ${bus['driver_name'] ?? 'Unassigned'}\nRoute: ${bus['route_name'] ?? 'No Route'}",
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      isThreeLine: true,
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () async {
                                          final res = await ApiService.deleteBus(bus['id']);
                                          if (res['success'] == true) {
                                            _loadAdminData();
                                          }
                                        },
                                      ),
                                    ),
                                  )),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: darkRed,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() => _currentIndex = index);
            if (index == 1) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUserPage()));
            } else if (index == 2) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverMapPage()));
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Users'),
            BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Live Map'),
          ],
        ),
      ),
    );
  }

  Widget _statBadge(String label, String count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget buildCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: darkRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: darkRed, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  void _showCreateRouteDialog(BuildContext context) {
    final routeNameCtrl = TextEditingController();
    final stopNameCtrl = TextEditingController();
    List stopsList = [];
    bool isSearchingStop = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Create New Route",
            style: TextStyle(color: darkRed, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: routeNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Route Name (e.g. Campus - Tongi)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  "Add Bus Stops (Enter Place Name):",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stopNameCtrl,
                        decoration: const InputDecoration(
                          hintText: "e.g. Chandra, Gazipur",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: darkRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                      onPressed: isSearchingStop
                          ? null
                          : () async {
                              final place = stopNameCtrl.text.trim();
                              if (place.isEmpty) return;

                              setDialogState(() => isSearchingStop = true);
                              final geo = await ApiService.getCoordinatesFromPlace(place);
                              setDialogState(() => isSearchingStop = false);

                              if (geo['success'] == true) {
                                setDialogState(() {
                                  stopsList.add({
                                    "name": place,
                                    "lat": geo['lat'],
                                    "lng": geo['lng'],
                                  });
                                  stopNameCtrl.clear();
                                });
                              } else if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("'$place' পাওয়া যায়নি, সঠিক নাম লিখুন")),
                                );
                              }
                            },
                      child: isSearchingStop
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text("Add"),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (stopsList.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(stopsList.length, (index) {
                      return Chip(
                        backgroundColor: darkRed.withOpacity(0.1),
                        label: Text(
                          "${index + 1}. ${stopsList[index]['name']}",
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: darkRed),
                        ),
                        deleteIcon: const Icon(Icons.close, size: 16, color: darkRed),
                        onDeleted: () {
                          setDialogState(() => stopsList.removeAt(index));
                        },
                      );
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: darkRed, foregroundColor: Colors.white),
              onPressed: () async {
                if (routeNameCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final res = await ApiService.createRoute(
                  routeName: routeNameCtrl.text.trim(),
                  stops: stopsList,
                );
                if (res['success'] == true) {
                  _loadAdminData();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Route & GPS coordinates saved!")),
                    );
                  }
                }
              },
              child: const Text("Save Route"),
            ),
          ],
        ),
      ),
    );
  }

  void _showAssignBusDialog(BuildContext context) {
    if (_drivers.isEmpty || _routes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please ensure at least 1 Driver and 1 Route exist first!")),
      );
      return;
    }

    final busNumCtrl = TextEditingController();
    final plateCtrl = TextEditingController();
    int selectedDriverId = _drivers.first['id'];
    int selectedRouteId = _routes.first['id'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Assign Bus to Driver",
            style: TextStyle(color: darkRed, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: busNumCtrl,
                  decoration: const InputDecoration(
                    labelText: "Bus Name/Number (e.g. Bus-04)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: plateCtrl,
                  decoration: const InputDecoration(
                    labelText: "Plate Number (e.g. DHA-11-4520)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: selectedDriverId,
                  decoration: const InputDecoration(
                    labelText: "Select Driver",
                    border: OutlineInputBorder(),
                  ),
                  items: _drivers.map<DropdownMenuItem<int>>((d) {
                    return DropdownMenuItem<int>(
                      value: d['id'],
                      child: Text(
                        "${d['name']} (${d['email']})",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setDialogState(() => selectedDriverId = val!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: selectedRouteId,
                  decoration: const InputDecoration(
                    labelText: "Select Route",
                    border: OutlineInputBorder(),
                  ),
                  items: _routes.map<DropdownMenuItem<int>>((r) {
                    return DropdownMenuItem<int>(
                      value: r['id'],
                      child: Text(
                        r['route_name'],
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setDialogState(() => selectedRouteId = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: darkRed, foregroundColor: Colors.white),
              onPressed: () async {
                if (busNumCtrl.text.trim().isEmpty || plateCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final res = await ApiService.assignBus(
                  busNumber: busNumCtrl.text.trim(),
                  plateNumber: plateCtrl.text.trim(),
                  driverId: selectedDriverId,
                  routeId: selectedRouteId,
                );
                if (res['success'] == true) {
                  _loadAdminData();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Bus assigned to driver successfully!")),
                    );
                  }
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'] ?? "Failed to assign bus")),
                  );
                }
              },
              child: const Text("Assign Bus"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: darkRed),
            accountName: Text(
              widget.adminName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(widget.adminEmail),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings_rounded, color: darkRed, size: 32),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined, color: darkRed),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline_rounded, color: darkRed),
            title: const Text("Manage Users"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUserPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.directions_bus_outlined, color: darkRed),
            title: const Text("Monitor Live Buses"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverMapPage()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
            },
          ),
        ],
      ),
    );
  }
}