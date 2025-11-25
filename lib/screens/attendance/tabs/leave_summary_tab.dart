// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:employee_management_app/services/api_service.dart';

class LeaveSummaryTab extends StatefulWidget {
  const LeaveSummaryTab({super.key});

  @override
  State<LeaveSummaryTab> createState() => _LeaveSummaryTabState();
}

class _LeaveSummaryTabState extends State<LeaveSummaryTab> {
  Map<String, dynamic>? _leaveBalances;
  bool _isLoading = true;
  String? _employeeId;

  @override
  void initState() {
    super.initState();
    _loadEmployeeIdAndFetchData();
  }

  Future<void> _loadEmployeeIdAndFetchData() async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getString('employeeId');
    if (employeeId != null) {
      setState(() {
        _employeeId = employeeId;
      });
      await _fetchLeaveBalances();
    }
  }

  Future<void> _fetchLeaveBalances() async {
    try {
      final response = await ApiService.fetchLeaveBalances(_employeeId!);
      setState(() {
        _leaveBalances = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Handle error appropriately
    }
  }

  void _showHolidayDetails(BuildContext context, String type) {
    final Map<String, List<Map<String, String>>> holidayList = {
      "Government Holidays": [
        {"name": "New Year", "date": "January 1, 2025"},
        {"name": "Republic Day", "date": "January 26, 2025"},
        {"name": "Holi", "date": "March 15, 2025"},
        {"name": "Good Friday", "date": "April 18, 2025"},
        {"name": "Independence Day", "date": "August 15, 2025"},
        {"name": "Gandhi Jayanti", "date": "October 2, 2025"},
        {"name": "Diwali", "date": "October 20, 2025"},
        {"name": "Christmas", "date": "December 25, 2025"},
      ],
      "Restricted Holidays": [
        {"name": "Maha Shivratri", "date": "February 28, 2025"},
        {"name": "Raksha Bandhan", "date": "August 9, 2025"},
        {"name": "Janmashtami", "date": "August 16, 2025"},
        {"name": "Ganesh Chaturthi", "date": "August 28, 2025"},
        {"name": "Dussehra", "date": "October 1, 2025"},
        {"name": "Guru Nanak Jayanti", "date": "November 5, 2025"},
      ],
    };

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            type,
            style: TextStyle(
              color: type == "Government Holidays" 
                  ? Colors.blue.shade700 
                  : Colors.orange.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == "Government Holidays"
                      ? "List of mandatory holidays for the year:"
                      : "Optional holidays (maximum 2 can be availed):",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ...holidayList[type]!.map((holiday) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: type == "Government Holidays"
                            ? Colors.blue.shade700
                            : Colors.orange.shade700,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              holiday["name"]!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              holiday["date"]!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Close",
                style: TextStyle(
                  color: type == "Government Holidays"
                      ? Colors.blue.shade700
                      : Colors.orange.shade700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.white],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildYearSelector(),
            const SizedBox(height: 24),
            _buildOverallProgress(),
            const SizedBox(height: 24),
            _buildLeaveTypeBreakdown(),
            const SizedBox(height: 24),
            _buildHolidaySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildYearSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Leave Summary 2025",  // Updated year
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  "2025",  // Updated year
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallProgress() {
    if (_leaveBalances == null) {
      return const Center(child: Text('No leave data available'));
    }

    final totalLeaves = _leaveBalances!['totalAllocated'] ?? 0;
    final usedLeaves = _leaveBalances!['totalUsed'] ?? 0;
    final remainingLeaves = totalLeaves - usedLeaves;
    final percentage = totalLeaves > 0 ? usedLeaves / totalLeaves : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CircularPercentIndicator(
                radius: 60,
                lineWidth: 12,
                percent: percentage.clamp(0.0, 1.0),
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$remainingLeaves',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Days\nLeft',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                progressColor: Colors.blue.shade700,
                backgroundColor: Colors.blue.shade100,
              ),
              Column(
                children: [
                  _buildStatItem('Total Leaves', '$totalLeaves', Colors.blue.shade700),
                  const SizedBox(height: 16),
                  _buildStatItem('Used Leaves', '$usedLeaves', Colors.orange.shade700),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveTypeBreakdown() {
    if (_leaveBalances == null || _leaveBalances!['balances'] == null) {
      return const Center(child: Text('No leave type data available'));
    }

    final leaveTypes = _leaveBalances!['balances'] as Map<String, dynamic>;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Leave Type Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 20),
          ...leaveTypes.entries.map((entry) {
            final type = entry.key;
            final data = entry.value as Map<String, dynamic>;
            final allocated = data['allocated'] ?? 0;
            final used = data['used'] ?? 0;
            final pending = (data['pending'] ?? 0).toDouble();
            return _buildLeaveTypeItem(
              type,
              '$used/$allocated',
              Colors.blue,
              pending: pending,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLeaveTypeItem(String type, String status, MaterialColor color, {double pending = 0}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                type,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  if (pending > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${pending.toStringAsFixed(1)} pending',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _calculateProgressValue(status),
            backgroundColor: color.shade100,
            valueColor: AlwaysStoppedAnimation<Color>(color.shade600),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  double _calculateProgressValue(String status) {
    final parts = status.split('/');
    final used = double.parse(parts[0]);
    final allocated = double.parse(parts[1]);
    if (allocated == 0) return 0.0;
    return (used / allocated).clamp(0.0, 1.0);
  }

  Widget _buildHolidaySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Holidays",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildHolidayCard(
                  "Government Holidays",
                  "12",
                  Icons.account_balance,
                  Colors.blue.shade700,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildHolidayCard(
                  "Restricted Holidays",
                  "8",
                  Icons.event_busy,
                  Colors.orange.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildHolidayCard(String title, String count, IconData icon, Color color) {
    return Builder(
      builder: (BuildContext context) => GestureDetector(
        onTap: () => _showHolidayDetails(context, title),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 12),
              Text(
                count,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: color.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}