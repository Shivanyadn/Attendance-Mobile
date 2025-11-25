// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tabs/request_leave_tab.dart';
import 'tabs/leave_summary_tab.dart';
import 'tabs/leave_status_tab.dart';
import 'tabs/attendance_tab.dart';
import 'tabs/salary_slip_tab.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _employeeId = '';
  String _employeePhoto = ''; // Add this line

  // Titles for each tab
  final List<String> _tabTitles = [
    "Request Leave",
    "Leave Summary",
    "Leave Status",
    "Attendance",
    "Salary Slip",
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Update the header title when the tab changes
    });
    _loadEmployeeId(); // Add this line to load the employee ID
  }

  Future<void> _loadEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _employeeId = prefs.getString('employeeId') ?? '';
      _employeePhoto = prefs.getString('employeePhoto') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Enhanced Gradient Header
          Container(
            height: 150,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.shade600,
                  Colors.blue.shade600,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Enhanced Header with Animation
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                _tabTitles[_tabController.index],
                                key: ValueKey(_tabController.index),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "Employee ID: $_employeeId",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Hero(
                        tag: 'profile_avatar',
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 28,
                            backgroundImage: _employeePhoto.isNotEmpty
                                ? NetworkImage(_employeePhoto.startsWith('http:')
                                    ? _employeePhoto.replaceFirst('http:', 'https:')
                                    : _employeePhoto)
                                : const AssetImage('assets/images/profile_placeholder.png') as ImageProvider,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Enhanced TabBar
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      shape: BoxShape.circle, // Ensures the indicator is circular
                      color: Colors.blue.shade600,
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.grey.shade700,
                    tabs: const [
                      Tab(icon: Icon(Icons.request_page)),
                      Tab(icon: Icon(Icons.summarize)),
                      Tab(icon: Icon(Icons.check_circle)),
                      Tab(icon: Icon(Icons.bar_chart)),
                      Tab(icon: Icon(Icons.receipt)),
                    ],
                  ),
                ),
                // Enhanced TabBarView
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: TabBarView(
                      controller: _tabController,
                      children: const [
                        RequestLeaveTab(),
                        LeaveSummaryTab(),
                        LeaveStatusTab(),
                        AttendanceTab(),
                        SalarySlipTab(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}