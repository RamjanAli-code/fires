import 'package:flutter/material.dart';
import 'package:smart_bus_traker/location_page.dart';
import 'api_service.dart';
import 'driver_map_page.dart';
import 'login_page.dart';

class DriverHome extends StatefulWidget {
  final int driverId;

  const DriverHome({super.key, this.driverId = 1});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isTogglingTrip = false;

  int? _busId;
  String _driverName = "Loading...";
  String _driverEmail = "";
  String _busNumber = "Not Assigned";
  String _plateNumber = "";
  String _routeName = "No Route Assigned";
  List<dynamic> _stops = [];
  bool _isOnTrip = false;
  List<dynamic> _alerts = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    final res = await ApiService.getDriverDashboard(widget.driverId);

    if (res['success'] == true && mounted) {
      final data = res['data'];
      setState(() {
        _busId = data['bus_id'];
        _driverName = data['driver_name'] ?? "Bus Driver";
        _driverEmail = data['driver_email'] ?? "";
        _busNumber = data['bus_number'] ?? "Unassigned Bus";
        _plateNumber = data['plate_number'] ?? "";
        _routeName = data['route_name'] ?? "No Route";
        _stops = data['stops'] ?? [];
        _isOnTrip = res['activeTrip'] != null;
        _alerts = res['alerts'] ?? [];
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleToggleTrip() async {
    if (_busId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No bus assigned to your account!")),
      );
      return;
    }

    setState(() => _isTogglingTrip = true);
    final action = _isOnTrip ? 'END' : 'START';

    final res = await ApiService.toggleTrip(
      busId: _busId!,
      driverId: widget.driverId,
      action: action,
    );

    if (res['success'] == true && mounted) {
      setState(() {
        _isOnTrip = (res['status'] == 'ON_TRIP');
        _isTogglingTrip = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _isOnTrip ? Colors.green : Colors.orange[800],
          content: Text(
            _isOnTrip ? "Trip Started! Students can now track your bus." : "Trip Ended & Marked as Completed.",
          ),
        ),
      );
    } else if (mounted) {
      setState(() => _isTogglingTrip = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreyBg,
      drawer: _buildDriverDrawer(context),
      appBar: AppBar(
        title: const Text(
          "Driver Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: darkRed,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                onPressed: () => _showDriverNotifications(context),
              ),
              if (_alerts.isNotEmpty)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_alerts.length}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: darkRed))
            : RefreshIndicator(
                color: darkRed,
                onRefresh: _loadDashboardData,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        child: Column(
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
                                      Icons.directions_bus_rounded,
                                      size: 42,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _busNumber,
                                    style: const TextStyle(
                                      fontSize: 21,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_plateNumber.isNotEmpty)
                                    Text(
                                      _plateNumber,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.white70,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Route: $_routeName",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 9,
                                          color: _isOnTrip ? const Color(0xFF10B981) : Colors.amberAccent,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _isOnTrip ? "Status: ON TRIP (Live)" : "Status: Ready to Start",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: _isTogglingTrip ? null : _handleToggleTrip,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isOnTrip ? Colors.red[800] : const Color(0xFF0F9D58),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 3,
                                ),
                                icon: _isTogglingTrip
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : Icon(_isOnTrip ? Icons.stop_circle_outlined : Icons.play_circle_fill),
                                label: Text(
                                  _isOnTrip ? "END CURRENT TRIP" : "START NEW TRIP",
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            buildButton(
                              context,
                              title: "Start Location",
                              subtitle: "Begin live GPS tracking for students",
                              icon: Icons.my_location_rounded,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LocationPage()),
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            buildButton(
                              context,
                              title: "View My Routes (${_stops.length} Stops)",
                              subtitle: _routeName,
                              icon: Icons.route_rounded,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const DriverMapPage()),
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            buildButton(
                              context,
                              title: "Send Bus Alert",
                              subtitle: "Notify students about traffic delay or breakdown",
                              icon: Icons.warning_amber_rounded,
                              onTap: () => _showSendAlertDialog(context),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.headset_mic_outlined, size: 15, color: Colors.grey),
                              SizedBox(width: 6),
                              Text(
                                "Need Help? Contact Dispatch Support",
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "UFTB Smart Bus • Version 2.0.0",
                            style: TextStyle(color: Colors.black38, fontSize: 11),
                          ),
                        ],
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
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LocationPage()));
            } else if (index == 2) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverMapPage()));
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.my_location_rounded), label: 'Start GPS'),
            BottomNavigationBarItem(icon: Icon(Icons.alt_route_rounded), label: 'My Route'),
          ],
        ),
      ),
    );
  }

  Widget buildButton(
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

  Widget _buildDriverDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: darkRed),
            accountName: Text(
              "$_driverName ($_busNumber)",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            accountEmail: Text(_driverEmail.isNotEmpty ? _driverEmail : "driver@uftb.ac.bd"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.directions_bus_rounded, color: darkRed, size: 32),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined, color: darkRed),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.my_location_outlined, color: darkRed),
            title: const Text("Start GPS Location"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LocationPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.route_outlined, color: darkRed),
            title: const Text("View Assigned Route"),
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

void _showSendAlertDialog(BuildContext context) {
    if (_busId == null) return;
    String selectedType = 'DELAY';
    final TextEditingController msgController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Broadcast Bus Alert",
            style: TextStyle(color: darkRed, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true, 
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: "Alert Type",
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'DELAY',
                      child: Text(
                        "Traffic Delay (DELAY)",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'BREAKDOWN',
                      child: Text(
                        "Bus Breakdown (BREAKDOWN)",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'INFO',
                      child: Text(
                        "General Info (INFO)",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                  onChanged: (val) => setDialogState(() => selectedType = val!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: msgController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: "e.g., 15 mins late due to jam at Chandra...",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkRed,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (msgController.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final res = await ApiService.sendAlert(
                  busId: _busId!,
                  message: msgController.text.trim(),
                  type: selectedType,
                );
                if (res['success'] == true) {
                  _loadDashboardData();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Alert sent to all students!")),
                    );
                  }
                }
              },
              child: const Text("Send Alert"),
            ),
          ],
        ),
      ),
    );
  }

  void _showDriverNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Recent Bus Alerts",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkRed),
            ),
            const SizedBox(height: 12),
            if (_alerts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text("No alerts broadcasted yet.")),
              )
            else
              ..._alerts.map((alert) => ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: darkRed.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        alert['type'] == 'BREAKDOWN' ? Icons.build_circle : Icons.campaign,
                        color: darkRed,
                      ),
                    ),
                    title: Text(alert['type'] ?? 'INFO', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(alert['message'] ?? ''),
                  )),
          ],
        ),
      ),
    );
  }
}