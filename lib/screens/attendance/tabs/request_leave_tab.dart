// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously,

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:employee_management_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RequestLeaveTab extends StatefulWidget {
  const RequestLeaveTab({super.key});

  @override
  _RequestLeaveTabState createState() => _RequestLeaveTabState();
}

class _RequestLeaveTabState extends State<RequestLeaveTab> {
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  String? _employeeId; // Add this declaration

  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedLeaveType;
  bool _isHalfDay = false;
  String _selectedHalfDayType = 'First Half';
  bool _isLoading = true;

  Map<String, LeaveInfo> leaveBalances = {};

  @override
  void initState() {
    super.initState();
    _loadEmployeeId();
    _fetchLeaveBalances();
  }

  Future<void> _loadEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getString('employeeId');
    setState(() {
      _employeeId = employeeId;
    });
  }

  Future<void> _fetchLeaveBalances() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final employeeId = prefs.getString('employeeId');
      
      if (employeeId == null) {
        throw Exception('Employee ID not found');
      }

      final response = await ApiService.fetchLeaveBalances(employeeId);
      
      if (response['balances'] != null) {
        final leaveData = response['balances'];
        setState(() {
          leaveBalances = {
            "Earned Leave (EL)": LeaveInfo(
              total: leaveData['EL']['allocated'].toDouble(),
              used: leaveData['EL']['used'].toDouble(),
              description: "Earned Leave Balance"
            ),
            "Sick Leave (SL)": LeaveInfo(
              total: leaveData['SL']['allocated'].toDouble(),
              used: leaveData['SL']['used'].toDouble(),
              description: "Sick Leave Balance"
            ),
            "Casual Leave (CL)": LeaveInfo(
              total: leaveData['CL']['allocated'].toDouble(),
              used: leaveData['CL']['used'].toDouble(),
              description: "Casual Leave Balance"
            ),
            "Compensatory Off": LeaveInfo(
              total: leaveData['CompOff']['allocated'].toDouble(),
              used: leaveData['CompOff']['used'].toDouble(),
              description: "Compensatory Off Balance"
            ),
          };
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading leave balances: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null; // Reset end date if it's before start date
          }
        } else {
          if (_startDate != null && picked.isBefore(_startDate!)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("End date cannot be before start date.")),
            );
          } else {
            _endDate = picked;
          }
        }
      });
    }
  }

  void _clearForm() {
    setState(() {
      _reasonController.clear();
      _startDate = null;
      _endDate = null;
      _selectedLeaveType = null;
    });
  }

  void _submitRequest() async {
    if (_selectedLeaveType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a leave type.")),
      );
      return;
    }
    if (_reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please provide a reason for leave.")),
      );
      return;
    }
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both start and end dates.")),
      );
      return;
    }
    if (_contactController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please provide an emergency contact number.")),
      );
      return;
    }

    // Extract the leave type code correctly
    String leaveTypeCode;
    switch (_selectedLeaveType) {
      case "Earned Leave (EL)":
        leaveTypeCode = "EL";
        break;
      case "Sick Leave (SL)":
        leaveTypeCode = "SL";
        break;
      case "Casual Leave (CL)":
        leaveTypeCode = "CL";
        break;
      case "Compensatory Off":
        leaveTypeCode = "CompOff";
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid leave type selected")),
        );
        return;
    }
    
    if (_isHalfDay && !['First Half', 'Second Half'].contains(_selectedHalfDayType)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid half day type. Must be either 'First Half' or 'Second Half'")),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final employeeId = prefs.getString('employeeId');
      
      if (employeeId == null || employeeId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee ID not found. Please login again.")),
        );
        return;
      }

      final Map<String, dynamic> leaveRequest = {
        'employeeId': employeeId,
        'leaveType': leaveTypeCode,
        'startDate': _startDate!.toIso8601String().split('T')[0], // Format as YYYY-MM-DD
        'endDate': _endDate!.toIso8601String().split('T')[0], // Format as YYYY-MM-DD
        'reason': _reasonController.text,
        'isHalfDay': _isHalfDay,
        'halfDayType': _isHalfDay ? _selectedHalfDayType : null,
        'emergencyContact': _contactController.text, // Add emergency contact
      };

      final response = await ApiService.requestLeave(leaveRequest);

      if (response['message'] == 'Leave request submitted successfully') {
        // Update local leave balance if provided in response
        if (response['leaveBalance'] != null) {
          final leaveBalance = response['leaveBalance'];
          final leaveType = _selectedLeaveType!;
          if (leaveBalances.containsKey(leaveType)) {
            setState(() {
              leaveBalances[leaveType] = LeaveInfo(
                total: leaveBalance['allocated'].toDouble(),
                used: leaveBalance['used'].toDouble(),
                description: leaveBalances[leaveType]!.description,
              );
            });
          }
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'])),
        );
        _clearForm();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? response['error'] ?? 'Failed to submit leave request')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting leave request: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Add employee ID display
                  if (_employeeId != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Employee ID: $_employeeId',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  _buildLeaveBalanceSection(),
                  const SizedBox(height: 20),
                  _buildLeaveRequestForm(),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveBalanceSection() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade700,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  "Leave Balances",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leaveBalances.length,
            itemBuilder: (context, index) {
              String type = leaveBalances.keys.elementAt(index);
              LeaveInfo info = leaveBalances[type]!;
              return _buildLeaveBalanceItem(type, info);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveBalanceItem(String type, LeaveInfo info) {
    return ListTile(
      title: Text(type, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(info.description),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${info.total - info.used}/${info.total}',
            style: TextStyle(
              color: Colors.blue.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Available',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
      onTap: () {
        setState(() {
          _selectedLeaveType = type;
        });
      },
      selected: _selectedLeaveType == type,
      selectedTileColor: Colors.blue.shade50,
    );
  }

  Widget _buildLeaveRequestForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Leave Request Details", Icons.description),
            const SizedBox(height: 16),
            _buildDateSelection(),
            const SizedBox(height: 16),
            _buildHalfDayToggle(),
            const SizedBox(height: 16),
            _buildReasonField(),
            const SizedBox(height: 16),
            _buildContactField(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue.shade700),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Select Dates",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _startDate == null
                        ? "Start Date"
                        : DateFormat('MMM dd, yyyy').format(_startDate!),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _endDate == null
                        ? "End Date"
                        : DateFormat('MMM dd, yyyy').format(_endDate!),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHalfDayToggle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Switch(
              value: _isHalfDay,
              onChanged: (value) {
                setState(() {
                  _isHalfDay = value;
                });
              },
            ),
            const Text("Half Day Leave"),
          ],
        ),
        if (_isHalfDay)
          Row(
            children: [
              Radio(
                value: 'First Half',
                groupValue: _selectedHalfDayType,
                onChanged: (value) {
                  setState(() {
                    _selectedHalfDayType = value.toString();
                  });
                },
              ),
              const Text('First Half'),
              Radio(
                value: 'Second Half',
                groupValue: _selectedHalfDayType,
                onChanged: (value) {
                  setState(() {
                    _selectedHalfDayType = value.toString();
                  });
                },
              ),
              const Text('Second Half'),
            ],
          ),
      ],
    );
  }

  Widget _buildReasonField() {
    return TextField(
      controller: _reasonController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: "Reason for Leave",
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildContactField() {
    return TextField(
      controller: _contactController,
      decoration: InputDecoration(
        labelText: "Emergency Contact",
        prefixIcon: const Icon(Icons.phone),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _submitRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.send, color: Colors.white),
            label: const Text(
              "Submit Request",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _clearForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.clear, color: Colors.white),
            label: const Text(
              "Clear Form",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
        ],
      );
    }
  }


class LeaveInfo {
  final double total;  // Changed from int to double
  double used;
  final String description;

  LeaveInfo({
    required this.total,
    required this.used,
    required this.description,
  });

  // Define the '<' operator to compare leave balance
  bool operator <(double days) {
    return (total - used) < days;
  }

  // Define the '-' operator to deduct leave days
  LeaveInfo operator -(double days) {
    return LeaveInfo(
      total: total,
      used: used + days,
      description: description,
    );
  }
}