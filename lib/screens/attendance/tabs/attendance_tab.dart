// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:employee_management_app/services/api_service.dart';
import 'package:intl/intl.dart';

class AttendanceTab extends StatefulWidget {
  const AttendanceTab({super.key});

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  Map<String, dynamic>? _performanceData;
  bool _isLoading = true;
  String? _employeeId;
  Map<String, dynamic>? _recentActivities;
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _toDate = DateTime.now();
  Map<String, dynamic>? _reportData;
  bool _showAllActivities = false;

  @override
  void initState() {
    super.initState();
    // Initialize with current month
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, 1);
    _toDate = DateTime(now.year, now.month + 1, 0);
    _loadEmployeeIdAndFetchData();
  }

  Future<void> _loadEmployeeIdAndFetchData() async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getString('employeeId');
    if (employeeId != null) {
      setState(() {
        _employeeId = employeeId;
      });
      await _fetchPerformanceData();
      await _fetchRecentActivities();
      await _fetchNewAttendanceReport(); // Add this line to fetch report data
    }
  }

  Future<void> _fetchNewAttendanceReport() async {
    if (_employeeId == null) return;

    try {
      // Format dates as YYYY-MM-DD
      final fromDateStr = DateFormat('yyyy-MM-dd').format(_fromDate);
      final toDateStr = DateFormat('yyyy-MM-dd').format(_toDate);
      
      final response = await ApiService.getNewAttendanceReport(
        _employeeId!,
        fromDateStr,
        toDateStr,
      );
  
      if (response['success'] == true) {
        setState(() {
          _reportData = response['data'];
        });
      } else {
        throw Exception('Failed to fetch attendance report');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading attendance report: $e')),
      );
    }
  }

  Future<void> _fetchRecentActivities() async {
    if (_employeeId == null) return;

    try {
      final response = await ApiService.getRecentActivities(_employeeId!);
      final activities = response['data']['activities'] as List;
      
      // Format the activities before setting state
      final formattedActivities = activities.map((activity) {
        final date = DateTime.parse(activity['date']);
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));
        
        // Update displayDate for today and yesterday
        String displayDate = activity['displayDate'];
        if (date.year == now.year && date.month == now.month && date.day == now.day) {
          displayDate = 'Today';
        } else if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
          displayDate = 'Yesterday';
        }
        
        // Format time in 12-hour format
        String time = activity['time'] ?? 'N/A';
        if (time != 'N/A') {
          final timeComponents = time.split(':');
          if (timeComponents.length >= 2) {
            int hour = int.parse(timeComponents[0]);
            final minute = timeComponents[1].split(' ')[0];
            final isPM = hour >= 12;
            hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
            time = '$hour:$minute ${isPM ? 'PM' : 'AM'}';
          }
        }
        
        return {
          ...activity,
          'displayDate': displayDate,
          'time': time,
        };
      }).toList();

      setState(() {
        _recentActivities = {
          ...response['data'],
          'activities': formattedActivities,
        };
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading recent activities: $e')),
      );
    }
}

  Widget _buildAttendanceHistory() {
    if (_recentActivities == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final activities = _recentActivities!['activities'] as List;
    final displayedActivities = _showAllActivities ? activities : activities.take(3).toList();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent Activity",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
              if (activities.length > 3) TextButton(
                onPressed: () {
                  setState(() {
                    _showAllActivities = !_showAllActivities;
                  });
                },
                child: Text(
                  _showAllActivities ? "Show Less" : "View All",
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...displayedActivities.map((activity) => _buildActivityItem(
                date: activity['displayDate'],
                status: activity['status'],
                time: activity['time'] ?? 'N/A',
                color: activity['status'] == 'Present' 
                    ? Colors.green.shade600 
                    : Colors.red.shade600,
                isLate: activity['isLate'] ?? false,
              )),
        ],
      ),
    );
  }

  Future<void> _fetchPerformanceData() async {
    if (_employeeId == null) return;

    try {
      final startDate = DateTime.now().subtract(const Duration(days: 30));
      final endDate = DateTime.now();
      
      final response = await ApiService.getPerformanceOverview(
        _employeeId!,
        startDate: startDate,
        endDate: endDate,
      );

      setState(() {
        _performanceData = response['data'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading performance data: $e')),
      );
    }
  }

  Widget _buildPerformanceOverview() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_performanceData == null) {
      return const Center(child: Text('No performance data available'));
    }

    final rates = _performanceData!['rates'];
    final status = _performanceData!['performanceStatus'];

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "Performance Overview",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getStatusColor(status).withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,  // Add this line
                  children: [
                    Icon(_getStatusIcon(status), 
                      color: _getStatusColor(status), 
                      size: 16
                    ),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: TextStyle(
                        color: _getStatusColor(status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: CircularPercentIndicator(
                    radius: 50,
                    lineWidth: 10,
                    percent: (double.parse(rates['attendanceRate'].toString()) / 100).clamp(0.0, 1.0),
                    center: Text(
                      "${rates['attendanceRate']}%",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    progressColor: Colors.green.shade600,
                    backgroundColor: Colors.green.shade100,
                    circularStrokeCap: CircularStrokeCap.round,
                    footer: Container(
                      margin: const EdgeInsets.only(top: 8),
                      width: 100,
                      child: Text(
                        "Attendance Rate",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: CircularPercentIndicator(
                    radius: 50,
                    lineWidth: 10,
                    percent: (double.parse(rates['punctualityRate'].toString()) / 100).clamp(0.0, 1.0),
                    center: Text(
                      "${rates['punctualityRate']}%",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    progressColor: Colors.blue.shade600,
                    backgroundColor: Colors.blue.shade100,
                    circularStrokeCap: CircularStrokeCap.round,
                    footer: Container(
                      margin: const EdgeInsets.only(top: 8),
                      width: 100,
                      child: Text(
                        "Punctuality Rate",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: CircularPercentIndicator(
                    radius: 50,
                    lineWidth: 10,
                    percent: (double.parse(rates['overtimeRate'].toString()) / 100).clamp(0.0, 1.0),
                    center: Text(
                      "${rates['overtimeRate']}%",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    progressColor: Colors.orange.shade600,
                    backgroundColor: Colors.orange.shade100,
                    circularStrokeCap: CircularStrokeCap.round,
                    footer: Container(
                      margin: const EdgeInsets.only(top: 8),
                      width: 100,
                      child: Text(
                        "Overtime Rate",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'excellent':
        return Colors.green.shade700;
      case 'good':
        return Colors.blue.shade600;
      case 'needs improvement':
        return Colors.orange.shade700;
      case 'poor':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'excellent':
        return Icons.star;
      case 'good':
        return Icons.thumb_up;
      case 'needs improvement':
        return Icons.trending_up;
      case 'poor':
        return Icons.warning;
      default:
        return Icons.info;
    }
  }



  Widget _buildActivityItem({
    required String date,
    required String status,
    required String time,
    required Color color,
    bool isLate = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      status,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isLate) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Late",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.white],
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildPerformanceOverview(),
            _buildNewAttendanceReport(), // Add this line
            _buildAttendanceHistory(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _selectFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate,
      firstDate: DateTime(2020),
      lastDate: _toDate,
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked;
        // If toDate is before new fromDate, adjust it
        if (_toDate.isBefore(_fromDate)) {
          _toDate = _fromDate.add(const Duration(days: 30));
        }
      });
      await _fetchNewAttendanceReport();
    }
  }

  Future<void> _selectToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate,
      firstDate: _fromDate,
      lastDate: DateTime(2025, 12, 31), // Allow future dates up to 2025
    );

    if (picked != null) {
      setState(() {
        _toDate = picked;
        // If fromDate is after new toDate, adjust it
        if (_fromDate.isAfter(_toDate)) {
          _fromDate = _toDate.subtract(const Duration(days: 30));
        }
      });
      await _fetchNewAttendanceReport();
    }
  }

  

  Widget _buildNewAttendanceReport() {
    if (_reportData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final report = _reportData!['report'] as List?;
    final summary = _reportData!['summary'] as Map<String, dynamic>?;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Attendance Report",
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.date_range, size: 16, color: Colors.blue.shade700),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM yyyy').format(_fromDate),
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
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue.shade50,
                  Colors.blue.shade100.withOpacity(0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectFromDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, size: 20, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'From',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM dd, yyyy').format(_fromDate),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.arrow_forward, color: Colors.blue.shade700),
                ),
                Expanded(
                  child: InkWell(
                    onTap: _selectToDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, size: 20, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'To',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM dd, yyyy').format(_toDate),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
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
          if (summary != null) ...[  
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.analytics_outlined, color: Colors.blue.shade700),
                      const SizedBox(width: 12),
                      Text(
                        'Summary Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSummaryRow(
                    'Total Days',
                    summary['totalDays']?.toString() ?? '0',
                    Icons.calendar_month,
                    Colors.blue,
                    'Present Days',
                    summary['presentDays']?.toString() ?? '0',
                    Icons.check_circle,
                    Colors.green,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
                  _buildSummaryRow(
                    'Absent Days',
                    summary['absentDays']?.toString() ?? '0',
                    Icons.cancel,
                    Colors.red,
                    'Late Days',
                    summary['lateDays']?.toString() ?? '0',
                    Icons.timer_off,
                    Colors.orange,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
                  _buildSummaryRow(
                    'Holidays',
                    summary['holidays']?.toString() ?? '0',
                    Icons.celebration,
                    Colors.purple,
                    'Weekends',
                    summary['weekends']?.toString() ?? '0',
                    Icons.weekend,
                    Colors.teal,
                  ),
                ],
              ),
            ),
          ],
          if (report != null && report.isNotEmpty) ...[  
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dataTableTheme: DataTableThemeData(
                      headingTextStyle: TextStyle(
                        color: Colors.blue.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                      dataTextStyle: const TextStyle(color: Colors.black87),
                    ),
                  ),
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(Colors.blue.shade50),
                    columns: const [
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Check In')),
                      DataColumn(label: Text('Check Out')),
                      DataColumn(label: Text('Hours')),
                      DataColumn(label: Text('Remarks')),
                    ],
                      // ... existing code ...
  rows: report.map<DataRow>((record) {
    final date = record['date'] != null 
        ? DateFormat('MMM dd, yyyy').format(DateTime.parse(record['date']))
        : 'N/A';
    final status = record['status'] ?? 'N/A';
    final checkIn = record['punchInTime'] ?? 'N/A';
    final checkOut = record['punchOutTime'] ?? 'N/A';
    final hours = record['totalHoursWorked']?.toString() ?? 'N/A';
    String remarks = record['remarks'] ?? '';
    
    // Add 'Late' to remarks if isLate is true
    if (record['isLate'] == true) {
      remarks = remarks.isEmpty ? 'Late' : '$remarks, Late';
    }

    return DataRow(
      cells: [
        DataCell(Text(date)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(status),
              if (record['isLate'] == true) ...[                
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Late',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        DataCell(Text(checkIn)),
        DataCell(Text(checkOut)),
        DataCell(Text(hours)),
        DataCell(Text(remarks)),
      ],
    );
  }).toList(),
  // ... existing code ...
                  ),
                ),
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.event_busy, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No attendance records found',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'for the selected date range',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }


// Add this new method to your class
Widget _buildSummaryRow(String label1, String value1, IconData icon1, MaterialColor color1,
    String label2, String value2, IconData icon2, MaterialColor color2) {
  return Row(
    children: [
      Expanded(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color1.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon1, color: color1.shade700, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label1,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    value1,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color1.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 24),
      Expanded(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color2.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon2, color: color2.shade700, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label2,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    value2,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color2.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
}

