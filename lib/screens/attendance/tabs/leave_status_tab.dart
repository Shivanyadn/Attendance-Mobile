// ignore_for_file: deprecated_member_use, library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:employee_management_app/services/api_service.dart';

class LeaveStatusTab extends StatefulWidget {
  const LeaveStatusTab({super.key});

  @override
  _LeaveStatusTabState createState() => _LeaveStatusTabState();
}

class _LeaveStatusTabState extends State<LeaveStatusTab> {
  List<Map<String, dynamic>> _leaveData = [];
  bool _isLoading = true;
  String? _employeeId;
  String _sortOption = "Request Date";
  String? _selectedStatus;
  String _searchQuery = "";
  DateTime? _startDate;
  DateTime? _endDate;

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
      await _fetchLeaveHistory();
    }
  }

  Future<void> _fetchLeaveHistory() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.getLeaveHistory(_employeeId!);
      setState(() {
        _leaveData = List<Map<String, dynamic>>.from(response['leaveHistory']);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _leaveData = []; // Ensure leave data is empty on error
      });
      // Show a user-friendly message instead of the backend error
    }
  }

   void _showLeaveDetails(Map<String, dynamic> leave) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: LeaveDetailsCard(leave: leave),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    return FilterChip(
      selected: _selectedStatus == value,
      label: Text(label),
      onSelected: (bool selected) {
        setState(() {
          _selectedStatus = selected ? value : null;
        });
      },
    );
  }


  Widget _buildLeaveCard(Map<String, dynamic> leave) {
    final Color statusColor = _getStatusColor(leave['status']);
    final String duration = leave['numberOfDays'] == 1 
        ? '1 day' 
        : '${leave['numberOfDays']} days';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showLeaveDetails(leave),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${leave['leaveType']} Leave',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  _buildStatusChip(leave['status'], statusColor),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Duration', duration),
                  _buildInfoRow('Applied On', _formatDate(leave['appliedOn'])),
                  if (leave['approvalDate'] != null)
                    _buildInfoRow('Approved On', _formatDate(leave['approvalDate'])),
                  if (leave['reason'] != null)
                    _buildInfoRow('Reason', leave['reason'], maxLines: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredLeaves = _filterLeaveData();
    
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: 'Search leaves...',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.sort),
                        onSelected: (String value) {
                          setState(() {
                            _sortOption = value;
                            _sortLeaveData();
                          });
                        },
                        itemBuilder: (BuildContext context) => [
                          'Request Date',
                          'Approval Date',
                          'Type',
                          'Status',
                        ].map((String value) => PopupMenuItem<String>(
                          value: value,
                          child: Text(value),
                        )).toList(),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildFilterChip('All', null),
                      _buildFilterChip('Pending', 'Pending'),
                      _buildFilterChip('Approved', 'Approved'),
                      _buildFilterChip('Rejected', 'Rejected'),
                    ],
                  ),
                ),
                Expanded(
                  child: _leaveData.isEmpty
                    ? Center(
                        child: Card(
                          margin: const EdgeInsets.all(16),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_busy,
                                  size: 64,
                                  color: Colors.blue.shade300,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'No Leave Requests Found',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No leave history found for this employee',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredLeaves.length,
                        itemBuilder: (context, index) {
                          return _buildLeaveCard(filteredLeaves[index]);
                        },
                      ),
                ),
              ],
            ),
    );
  }

  void _sortLeaveData() {
    setState(() {
      if (_sortOption == "Request Date") {
        _leaveData.sort((a, b) => a["requestDate"].compareTo(b["requestDate"]));
      } else if (_sortOption == "Approval Date") {
        _leaveData.sort((a, b) => (a["approvalDate"] ?? "").compareTo(b["approvalDate"] ?? ""));
      } else if (_sortOption == "Type") {
        _leaveData.sort((a, b) => a["type"].compareTo(b["type"]));
      } else if (_sortOption == "Status") {
        _leaveData.sort((a, b) => a["status"].compareTo(b["status"]));
      }
    });
  }

  List<Map<String, dynamic>> _filterLeaveData() {
    return _leaveData.where((leave) {
      final matchesSearchQuery = _searchQuery.isEmpty ||
          leave["type"].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _selectedStatus == null || leave["status"] == _selectedStatus;
      final matchesDateRange = (_startDate == null || DateTime.parse(leave["requestDate"]).isAfter(_startDate!)) &&
          (_endDate == null || DateTime.parse(leave["requestDate"]).isBefore(_endDate!));
      return matchesSearchQuery && matchesStatus && matchesDateRange;
    }).toList();
  }
}


  Widget _buildStatusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getStatusIcon(status), size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Approved":
        return Colors.green;
      case "Pending":
        return Colors.orange;
      case "Rejected":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

 

  // Method to build a row displaying key-value information
  Widget _buildInfoRow(String label, String? value, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Method to format a date string into a readable format
  String _formatDate(String? date) {
    if (date == null) return 'N/A';
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('MMM d, yyyy').format(parsedDate);
    } catch (e) {
      return 'Invalid date';
    }
  }

  // Method to get the icon associated with a leave status
  IconData _getStatusIcon(String status) {
    switch (status) {
      case "Approved":
        return Icons.check_circle;
      case "Pending":
        return Icons.hourglass_top;
      case "Rejected":
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }


class LeaveDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> leave;
  final ScrollController scrollController;

  const LeaveDetailsSheet({
    required this.leave,
    required this.scrollController,
    super.key,
  });

  @override
  State<LeaveDetailsSheet> createState() => _LeaveDetailsSheetState();
}

class _LeaveDetailsSheetState extends State<LeaveDetailsSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 40), // Placeholder for alignment
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Leave type with icon
          Row(
            children: [
              const Icon(Icons.event_note, size: 28, color: Colors.blue),
              const SizedBox(width: 10),
              Text(
                widget.leave['type'] ?? 'N/A',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Leave details
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              children: [
                _buildInfoRow(Icons.info, 'Status', widget.leave['status']),
                _buildInfoRow(Icons.access_time, 'Duration', widget.leave['duration']),
                _buildInfoRow(Icons.calendar_today, 'Requested On', _formatDate(widget.leave['requestDate'])),
                if (widget.leave['approvalDate'] != null)
                  _buildInfoRow(Icons.check_circle, 'Approved On', _formatDate(widget.leave['approvalDate'])),
                if (widget.leave['approvedBy'] != null)
                  _buildInfoRow(Icons.person, 'Approved By', widget.leave['approvedBy']),
                if (widget.leave['reason'] != null)
                  _buildInfoRow(Icons.notes, 'Reason', widget.leave['reason']),
                if (widget.leave['comments'] != null)
                  _buildInfoRow(Icons.comment, 'Comments', widget.leave['comments']),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Method to build a row with an icon and key-value information
  Widget _buildInfoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blue.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Method to format a date string into a readable format
  String _formatDate(String? date) {
    if (date == null) return 'N/A';
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('MMM d, yyyy').format(parsedDate);
    } catch (e) {
      return 'Invalid date';
    }
  }
}

class LeaveDetailsCard extends StatelessWidget {
  final Map<String, dynamic> leave;

  const LeaveDetailsCard({
    required this.leave,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 40), // Placeholder for alignment
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Leave type with icon
          Row(
            children: [
              const Icon(Icons.event_note, size: 28, color: Colors.blue),
              const SizedBox(width: 10),
              Text(
                leave['type'] ?? 'N/A',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Leave details
          _buildInfoRow(Icons.info, 'Status', leave['status']),
          _buildInfoRow(Icons.access_time, 'Duration', 
            leave['isHalfDay'] 
              ? '${leave['numberOfDays']} day (${leave['halfDayType'] ?? ""})'
              : '${leave['numberOfDays']} day${leave['numberOfDays'] > 1 ? 's' : ''}'
          ),
          _buildInfoRow(Icons.calendar_today, 'Requested On', _formatDate(leave['appliedOn'])),
          if (leave['approvalDate'] != null)
            _buildInfoRow(Icons.check_circle, 'Approved On', _formatDate(leave['approvalDate'])),
          if (leave['approvedBy'] != null)
            _buildInfoRow(Icons.person, 'Approved By', leave['approvedBy']),
          if (leave['reason'] != null)
            _buildInfoRow(Icons.notes, 'Reason', leave['reason']),
          if (leave['comments'] != null)
            _buildInfoRow(Icons.comment, 'Comments', leave['comments']),
        ],
      ),
    );
  }

  // Method to build a row with an icon and key-value information
  Widget _buildInfoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blue.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Method to format a date string into a readable format
  String _formatDate(String? date) {
    if (date == null) return 'N/A';
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('MMM d, yyyy').format(parsedDate);
    } catch (e) {
      return 'Invalid date';
    }
  }
}
