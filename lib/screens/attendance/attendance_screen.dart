// ignore_for_file: library_private_types_in_public_api, deprecated_member_use, unused_element, avoid_print, use_build_context_synchronously

import 'package:employee_management_app/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:employee_management_app/config/routes.dart';
import 'package:employee_management_app/constants/app_constants.dart';
import 'employee_wise_attendance_page.dart';
import 'report_screen.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:geolocator/geolocator.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int _currentIndex = 0;
  String userName = '';
  String employeeId = '';
  String employeePhoto = '';
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _screens = [
      const DashboardScreen(),
      const EmployeeWiseAttendancePage(),
      const ReportScreen()
    ];
  }




  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString(AppConstants.keyUserName) ?? '';
      employeeId = prefs.getString(AppConstants.keyEmployeeId) ?? '';
      employeePhoto = prefs.getString(AppConstants.keyEmployeePhoto) ?? '';
      print('Loaded Employee ID: $employeeId');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex], // Display the selected screen
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // Update the selected tab
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: "Scan QR Code",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Reports",
          ),
        ],
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
      ),
    );
  }
}

// Dashboard Screen
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}


class _DashboardScreenState extends State<DashboardScreen> {
  Position? _currentLocation;
  String userName = '';
  String employeeId = '';
  String employeePhoto = '';

  bool isCalendarView = true;
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  Map<String, dynamic>? _monthlyStats;
  List<Map<String, String>> _leaveHistory = [];
  Map<DateTime, Map<String, dynamic>> _attendanceData = {};


  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    _loadUserData().then((_) {
      _fetchMonthlyStats();
      _fetchLeaveHistory();
      _fetchRecentActivities();
      _initializeLocation();
    });
  }

  

   Future<void> _initializeLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      setState(() {
        _currentLocation = position;
      });
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString(AppConstants.keyUserName) ?? '';
      employeeId = prefs.getString(AppConstants.keyEmployeeId) ?? '';
      employeePhoto = prefs.getString(AppConstants.keyEmployeePhoto) ?? '';
      print('Loaded Employee ID: $employeeId');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade100, Colors.blue.shade50],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Curved Header Section
              _buildCurvedHeader(),

              const SizedBox(height: 20),

              // Request Options
              _buildRequestOptions(),

              const SizedBox(height: 20),

              // Recent Requests
              _buildRecentRequests(),

              const SizedBox(height: 20),

              // Attendance Summary
              _buildAttendanceSummary(),

              const SizedBox(height: 20),

              // Calendar or Graph View
              _buildAttendanceViewSwitcher(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurvedHeader() {
    // Extract name from email
    String displayName = '';
    if (userName.contains('@')) {
      displayName = userName.split('@')[0];
      // Convert to title case and replace dots/underscores with space, then convert to uppercase
      displayName = displayName
          .split(RegExp(r'[._]'))
          .map((word) => word[0].toUpperCase() + word.substring(1))
          .join(' ')
          .toUpperCase();
    } else {
      displayName = userName.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, $displayName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Employee ID: $employeeId',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    if (_currentLocation != null)
                      Text(
                        'Location: ${_currentLocation!.latitude.toStringAsFixed(2)}, ${_currentLocation!.longitude.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage: employeePhoto.isNotEmpty
                        ? NetworkImage(employeePhoto)
                        : const AssetImage('assets/images/profile_placeholder.png') as ImageProvider,
                    radius: 35,
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.clear();
                      if (mounted) {
                        Navigator.pushReplacementNamed(context, AppRoutes.login);
                      }
                    },
                    tooltip: 'Logout',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _fetchMonthlyStats() async {
    if (employeeId.isEmpty) return;

    try {
      final now = DateTime.now();
      final response = await ApiService.getMonthlyStats(employeeId, month: now.month, year: now.year);
      if (response['success'] != false) {
        setState(() {
          _monthlyStats = response;
        });
      } else {
        print('Error: ${response["message"]}');
      }
    } catch (e) {
      print('Error fetching monthly stats: $e');
    }
  }

  Widget _buildRequestOptions() {
    // Get total leaves and leave counts by status from the API response
    final totalLeaves = _monthlyStats?['data']?['totalLeaves'] ?? 0;
    final leaveHistory = _leaveHistory;
    
    // Count leaves by status
    int pendingCount = 0;
    int approvedCount = 0;
    
    for (var leave in leaveHistory) {
      final status = leave['status'] ?? '';
      if (status == 'PENDING') {
        pendingCount++;
      } else if (status == 'APPROVED') {
        approvedCount++;
      }
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildRequestCard(
            "Leaves", 
            "$totalLeaves", 
            Colors.green, 
            Icons.lock_open
          ),
          _buildRequestCard(
            "Pending", 
            "$pendingCount", 
            Colors.blue, 
            Icons.calendar_today
          ),
          _buildRequestCard(
            "Approved", 
            "$approvedCount", 
            Colors.orange, 
            Icons.work_outline
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(String title, String count, Color color, IconData icon) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _showRequestPopup(title, count);
        },
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 6,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Icon(icon, size: 32, color: color),
                const SizedBox(height: 8),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRequestPopup(String title, String count) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text(
            '$title Details',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          content: Text(
            'You have $count $title requests.',
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Close',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchLeaveHistory() async {
    if (employeeId.isEmpty) return;

    try {
      final response = await ApiService.getLeaveHistory(employeeId);
      
      if (response['leaveHistory'] != null) {
        final leaveData = response['leaveHistory'] as List<dynamic>;
        setState(() {
          _leaveHistory = leaveData.map((leave) => {
            "date": leave['startDate']?.toString().split('T')[0] ?? '',
            "reason": '${leave['leaveType']} - ${leave['reason']}',
            "status": (leave['status']?.toString() ?? 'PENDING').toUpperCase(),
          }).toList().cast<Map<String, String>>();
        });
      } else {
        print('Invalid response structure: $response');
        setState(() {
          _leaveHistory = [];
        });
      }
    } catch (e) {
      print('Error fetching leave history: $e');
      setState(() {
        _leaveHistory = [];
      });
    }
  }

   Widget _buildRecentRequests() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent Requests Applications",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_leaveHistory.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'No leave history found',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            ..._leaveHistory.map((request) => _buildRequestTile(request)),
        ],
      ),
    );
  }

    Widget _buildRequestTile(Map<String, String> request) {
    Color statusColor;
    switch (request["status"]) {
      case "PENDING":
        statusColor = Colors.yellow.shade700;
        break;
      case "APPROVED":
        statusColor = Colors.green;
        break;
      case "REJECTED":
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Text(
            request["reason"]![0],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
        ),
        title: Text(
          request["reason"]!,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(request["date"]!),
        trailing: SizedBox(
          width: 110,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    request["status"]!,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (request["status"] == "PENDING")
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red, size: 20),
                  onPressed: () {
                    // Cancel request logic
                  },
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                  tooltip: "Cancel Request",
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceSummary() {
    final stats = {
      "Presents": _monthlyStats?['data']?['presentDays'] ?? 0,
      "Lates": _monthlyStats?['data']?['summary']?['punctualityIssues']?['lateArrivals'] ?? 0,
      "Absents": _monthlyStats?['data']?['absentDays'] ?? 0,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Your Attendance",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: stats.entries
                .map((entry) => _buildSummaryCard(entry.key, entry.value.toString()))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String count) {
    Color color;
    if (title == "Presents") {
      color = Colors.green;
    } else if (title == "Lates") {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceViewSwitcher() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isCalendarView = true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isCalendarView ? Colors.blue.shade700 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: isCalendarView ? Colors.white : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Calendar",
                            style: TextStyle(
                              color: isCalendarView ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isCalendarView = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: !isCalendarView ? Colors.blue.shade700 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pie_chart,
                            color: !isCalendarView ? Colors.white : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Analytics",
                            style: TextStyle(
                              color: !isCalendarView ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        isCalendarView ? _buildEnhancedCalendarView() : _buildEnhancedGraphView(),
      ],
    );
  }

  Widget _buildEnhancedGraphView() {
    if (_monthlyStats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final data = _monthlyStats!['data'];
    final totalDays = data['workingDays'] ?? 0;
    final presentDays = data['presentDays'] ?? 0;
    final absentDays = data['absentDays'] ?? 0;
    final lateArrivals = data['lateArrivals'] ?? 0;

    // Calculate percentages correctly - late arrivals are part of present days
    final presentPercentage = ((presentDays - lateArrivals) / totalDays * 100).toStringAsFixed(1);
    final latePercentage = (lateArrivals / totalDays * 100).toStringAsFixed(1);
    final absentPercentage = (absentDays / totalDays * 100).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 3),
        )],
      ),
      child: Column(children: [
        Text(
          'Attendance Analytics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: PieChart(PieChartData(
            sections: [
              if (presentDays - lateArrivals > 0)
                PieChartSectionData(
                  color: Colors.green,
                  value: presentDays - lateArrivals.toDouble(),
                  title: '$presentPercentage%',
                  radius: 60,
                  titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              if (lateArrivals > 0)
                PieChartSectionData(
                  color: Colors.orange,
                  value: lateArrivals.toDouble(),
                  title: '$latePercentage%',
                  radius: 60,
                  titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              if (absentDays > 0)
                PieChartSectionData(
                  color: Colors.red,
                  value: absentDays.toDouble(),
                  title: '$absentPercentage%',
                  radius: 60,
                  titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
                ),
            ],
          )),
        ),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _buildLegendItem('Present', Colors.green, '${presentDays - lateArrivals}'),
          const SizedBox(width: 20),
          _buildLegendItem('Late', Colors.orange, '$lateArrivals'),
          const SizedBox(width: 20),
          _buildLegendItem('Absent', Colors.red, '$absentDays'),
        ]),
      ]),
    );
  }

  Future<void> _fetchRecentActivities() async {
    if (employeeId.isEmpty) return;

    try {
      final response = await ApiService.getRecentActivities(employeeId);
      if (response['success'] != false) {
        final activities = response['data']['activities'] as List<dynamic>? ?? [];
        setState(() {
          _attendanceData = Map.fromEntries(
            activities.map((activity) {
              final date = DateTime.parse(activity['date'].toString());
              return MapEntry(
                DateTime.utc(date.year, date.month, date.day),
                {
                  'status': activity['status']?.toString() ?? 'Absent',
                  'time': activity['time']?.toString() ?? '--',
                  'isLate': activity['isLate'] ?? false,
                },
              );
            }),
          );
        });
      }
    } catch (e) {
      print('Error fetching recent activities: $e');
    }
  }

Widget _buildEnhancedCalendarView() {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      children: [
        // Calendar Header
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.blue.shade800),
                  const SizedBox(width: 8),
                  Text(
                    "Attendance Calendar",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Calendar Widget
        TableCalendar(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          calendarFormat: CalendarFormat.month,
          startingDayOfWeek: StartingDayOfWeek.monday,
          onPageChanged: (focusedDay) {
            setState(() {
              _focusedDay = focusedDay;
              // Fetch attendance data for the new month
              _fetchMonthlyStats();
            });
          },
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
            leftChevronIcon: Icon(Icons.chevron_left, color: Colors.blue.shade800),
            rightChevronIcon: Icon(Icons.chevron_right, color: Colors.blue.shade800),
            headerMargin: const EdgeInsets.symmetric(vertical: 8.0),
          ),
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, focusedDay) {
              final attendance = _attendanceData[DateTime.utc(day.year, day.month, day.day)];
              if (attendance != null) {
               final isLate = attendance['isLate'] == true;
              final status = attendance['status'];
              final color = _getEnhancedStatusColor(isLate ? 'late' : status);
                return Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.2),
                    border: Border.all(color: color.withOpacity(0.5), width: 1),
                  ),
                  child: Center(
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }
              return null;
            },
            selectedBuilder: (context, day, focusedDay) {
              return Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.shade700,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.shade200.withOpacity(0.5),
                      spreadRadius: 1,
                      blurRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
            todayBuilder: (context, day, focusedDay) {
              return Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue.shade700, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.shade100.withOpacity(0.5),
                      spreadRadius: 1,
                      blurRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
            _showAttendanceDetails(context, selectedDay, _attendanceData);
          },
        ),
        const Divider(thickness: 1),
        // Legend Section
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${_focusedDay.month}/${_focusedDay.year} Summary",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildLegendItem("Present", Colors.green, "${_getMonthStats(_focusedDay)['presentDays']}"),
                  _buildLegendItem("Late", Colors.orange, "${_getMonthStats(_focusedDay)['lateArrivals']}"),
                  _buildLegendItem("Absent", Colors.red, "${_getMonthStats(_focusedDay)['absentDays']}"),
                  _buildLegendItem("Week Off", Colors.pink, "${_getMonthStats(_focusedDay)['weekOffDays']}"),
                  _buildLegendItem("Holiday", Colors.blue, "${_getMonthStats(_focusedDay)['holidays']}"),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  // Add this method to calculate stats for a specific month
   Map<String, int> _getMonthStats(DateTime date) {
    Map<String, int> stats = {
      'presentDays': 0,
      'lateArrivals': 0,
      'absentDays': 0,
      'weekOffDays': 0,
      'holidays': 0,
    };

    final firstDay = DateTime(date.year, date.month, 1);
    final lastDay = DateTime(date.year, date.month + 1, 0);

    for (DateTime day = firstDay; day.isBefore(lastDay.add(const Duration(days: 1))); day = day.add(const Duration(days: 1))) {
      final attendance = _attendanceData[DateTime.utc(day.year, day.month, day.day)];
      if (attendance != null) {
        final status = attendance['status']?.toString().toLowerCase() ?? '';
        final isLate = attendance['isLate'] == true;

        if (status.contains('present')) {
          if (isLate) {
            stats['lateArrivals'] = (stats['lateArrivals'] ?? 0) + 1;
          } else {
            stats['presentDays'] = (stats['presentDays'] ?? 0) + 1;
          }
        } else if (status.contains('holiday')) {
          stats['holidays'] = (stats['holidays'] ?? 0) + 1;
        } else if (status.contains('sunday') || status.contains('saturday')) {
          stats['weekOffDays'] = (stats['weekOffDays'] ?? 0) + 1;
        } else if (status.contains('absent')) {
          stats['absentDays'] = (stats['absentDays'] ?? 0) + 1;
        }
      }
    }

    return stats;
  }

  Widget _buildLegendItem(String status, Color color, String count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                status,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                count,
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return Colors.green;
      case 'late':
        return Colors.orange;
      case 'absent':
        return Colors.red;
      case 'leave':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

    Color _getEnhancedStatusColor(String? status) {
    if (status == null) return Colors.grey;
    
    // Convert status to lowercase for case-insensitive comparison
    final lowercaseStatus = status.toLowerCase();
    
    // Check if it's a late arrival
    if (lowercaseStatus.contains('present') && status.contains('isLate')) {
      return Colors.orange;
    }
    
    // Handle different status types
    switch (lowercaseStatus) {
      case 'present':
        return Colors.green;
      case 'late':
        return Colors.orange;
      case 'absent':
        return Colors.red;
      case 'holiday':
        return Colors.blue;
      case 'sunday':
      case '4th saturday':
      case 'weekoff':
        return Colors.pink;
      default:
        // Check for specific patterns in the status
        if (lowercaseStatus.contains('holiday')) {
          return Colors.blue;
        } else if (lowercaseStatus.contains('saturday') || 
                   lowercaseStatus.contains('sunday')) {
          return Colors.pink;
        }
        return Colors.grey;
    }
  }


  void _showAttendanceDetails(BuildContext context, DateTime selectedDay, Map<DateTime, Map<String, dynamic>> attendanceData) {
    final attendance = attendanceData[DateTime.utc(selectedDay.year, selectedDay.month, selectedDay.day)];
    if (attendance != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Attendance Details'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Date: ${selectedDay.toString().split(' ')[0]}'),
                Text('Status: ${attendance['status']?.toString().toUpperCase()}'),
                Text('Time: ${attendance['time']}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Close'),
              ),
            ],
          );
        },
      );
    }
  }

}
