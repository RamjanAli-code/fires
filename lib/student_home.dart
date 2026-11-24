import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'student_map_page.dart';
import 'bus_schedule_page.dart';
import 'login_page.dart';

class StudentHome extends StatefulWidget {
  final String studentName;
  final String studentEmail;

  const StudentHome({
    super.key,
    this.studentName = "Student",
    this.studentEmail = "student@uftb.ac.bd",
  });

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  int _currentIndex = 0;
  bool _isLoading = true;

  List _activeTrips = [];
  List _alerts = [];

  Timer? _pollingTimer;
  int? _lastAlertId;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
    _pollingTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      _loadStudentData(silent: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadStudentData({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    final res = await ApiService.getStudentDashboard();
    if (res['success'] == true && mounted) {
      final List newAlerts = res['alerts'] ?? [];
      final List newActiveTrips = res['activeTrips'] ?? [];

      if (newAlerts.isNotEmpty) {
        final int latestId = newAlerts.first['id'];
        if (_lastAlertId != latestId) {
          _lastAlertId = latestId;

          if (silent || newActiveTrips.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: darkRed,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 5),
                  content: Row(
                    children: [
                      const Icon(Icons.notifications_active, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "${newAlerts.first['bus_number'] ?? 'Bus'}: ${newAlerts.first['message']}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  action: SnackBarAction(
                    label: "TRACK",
                    textColor: Colors.amberAccent,
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentMapPage()));
                    },
                  ),
                ),
              );
            });
          }
        }
      }

      setState(() {
        _activeTrips = newActiveTrips;
        _alerts = newAlerts;
        _isLoading = false;
      });
    } else if (mounted && !silent) {
      setState(() => _isLoading = false);
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : "ST";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreyBg,
      drawer: _buildAppDrawer(context),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: darkRed))
            : RefreshIndicator(
                color: darkRed,
                onRefresh: () => _loadStudentData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Builder(
                        builder: (context) => Row(
                          children: [
                            InkWell(
                              onTap: () => Scaffold.of(context).openDrawer(),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                                ),
                                child: const Icon(Icons.menu_rounded, color: darkRed, size: 24),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "UFTB Smart Bus Tracker",
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                  Text(
                                    "Welcome back, ${widget.studentName}",
                                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                IconButton(
                                  onPressed: () => _showNotificationsModal(context),
                                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
                                ),
                                if (_alerts.isNotEmpty)
                                  Positioned(
                                    right: 10,
                                    top: 10,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(color: darkRed, shape: BoxShape.circle),
                                      child: Text(
                                        '${_alerts.length}',
                                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_alerts.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.amber.shade700),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.orange.shade900),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "${_alerts.first['bus_number']} (${_alerts.first['type']}): ${_alerts.first['message']}",
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.orange.shade900),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const BusSchedulePage()));
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 3))],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search, color: darkRed, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _activeTrips.isNotEmpty
                                      ? "Active Route ➔ ${_activeTrips.first['route_name']}"
                                      : "Search bus schedules & routes...",
                                  style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                              ),
                              const Icon(Icons.tune, color: Colors.grey, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: _quickActionCard(
                              icon: Icons.calendar_month_rounded,
                              title: "Bus Schedule",
                              subtitle: "All departure times",
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusSchedulePage())),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _quickActionCard(
                              icon: Icons.map_rounded,
                              title: "Live Map",
                              subtitle: "View bus on map",
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentMapPage())),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Active Bus Status (${_activeTrips.length} Live)",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          InkWell(
                            onTap: () => _loadStudentData(),
                            child: const Text("Refresh", style: TextStyle(fontSize: 12, color: darkRed, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (_activeTrips.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.directions_bus_outlined, size: 48, color: Colors.grey),
                              SizedBox(height: 10),
                              Text(
                                "No Buses Currently On Trip",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Auto-updating every few seconds when a driver starts a trip.",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                            ],
                          ),
                        )
                      else
                        ..._activeTrips.map((trip) => _buildActiveBusCard(trip)),
                    ],
                  ),
                ),
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: darkRed,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 10,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BusSchedulePage()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentMapPage()));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded), label: "Schedule"),
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: "Live Map"),
        ],
      ),
    );
  }

  Widget _buildActiveBusCard(dynamic trip) {
    List stops = trip['stops'] ?? [];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.directions_bus_rounded, color: darkRed, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        trip['route_name'] ?? "Assigned Route",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                child: const Text(
                  "ON TRIP",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "${trip['bus_number']} (${trip['plate_number']})",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: darkRed),
          ),
          const SizedBox(height: 12),

          if (stops.isNotEmpty) ...[
            const Text("Route Stops & Progress", style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 10),
            _buildDynamicTimeline(stops),
            const SizedBox(height: 16),
          ],

          const Divider(height: 1),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_pin, size: 18, color: darkRed),
                  const SizedBox(width: 6),
                  Text(
                    "Driver: ${trip['driver_name'] ?? 'Assigned'}",
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Text(
                "${stops.length} Stops",
                style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentMapPage()));
              },
              icon: const Icon(Icons.location_on, color: Colors.white, size: 20),
              label: const Text(
                "Track Live Route",
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: darkRed),
            accountName: Text(widget.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            accountEmail: Text(widget.studentEmail),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                _getInitials(widget.studentName),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: darkRed),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined, color: darkRed),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined, color: darkRed),
            title: const Text("Bus Schedule"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const BusSchedulePage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined, color: darkRed),
            title: const Text("Live Tracking Map"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentMapPage()));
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

  void _showNotificationsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Live Bus Alerts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkRed)),
            const SizedBox(height: 12),
            if (_alerts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text("No new alerts from drivers.")),
              )
            else
              ..._alerts.take(4).map((alert) => ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: darkRed.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.campaign, color: darkRed),
                    ),
                    title: Text("${alert['bus_number']} • ${alert['type']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(alert['message'] ?? ''),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _quickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: darkRed.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: darkRed, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicTimeline(List stops) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(stops.length, (index) {
          final stopName = stops[index]['name'] ?? 'Stop ${index + 1}';
          final isLast = index == stops.length - 1;
          return Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: index == 0 ? darkRed : Colors.grey[400],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stopName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                      color: index == 0 ? darkRed : Colors.black54,
                    ),
                  ),
                ],
              ),
              if (!isLast)
                Container(
                  width: 35,
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
                  color: Colors.grey[300],
                ),
            ],
          );
        }),
      ),
    );
  }
}