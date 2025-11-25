// ignore_for_file: library_private_types_in_public_api, deprecated_member_use, avoid_print, use_build_context_synchronously

import 'package:employee_management_app/screens/attendance/qr_scanner_page.dart';
import 'package:employee_management_app/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmployeeWiseAttendancePage extends StatefulWidget {
  const EmployeeWiseAttendancePage({super.key});

  @override
  _EmployeeWiseAttendancePageState createState() => _EmployeeWiseAttendancePageState();
}

// First, let's add some state variables to track attendance options
class _EmployeeWiseAttendancePageState extends State<EmployeeWiseAttendancePage> {
  // Add these variables for user data
  String userName = '';
  String employeeId = '';
  String employeePhoto = '';
  
  // Existing variables
  String _selectedAttendanceType = 'inhouse';
  String _selectedPurpose = 'Site Visit';
  final List<String> _purposeOptions = [
    'Site Visit',
    'Client Meeting',
    'New Project Survey',
    'Field Supervision',
    'Others'
  ];
  String _selectedProject = '';
  List<String> _projectList = [];
  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _projectNameController = TextEditingController();
  final TextEditingController _otherReasonController = TextEditingController();
  XFile? _visitPhoto;

  @override
  void initState() {
    super.initState();
    _initializeGeolocator();
    _fetchProjects();
    _loadUserData(); // Add this line
  }

  // Add this method to load user data
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? '';
      employeeId = prefs.getString('employeeId') ?? '';
      employeePhoto = prefs.getString('employeePhoto') ?? '';
      print('Loaded Employee ID: $employeeId');
    });
  }

  // Update the _buildCurvedHeader method
  Widget _buildCurvedHeader() {
    // Format the user name to remove email part and capitalize properly
    String displayName = userName.split('@')[0];  // First split at @
    displayName = displayName.split('.').map((part) => 
      part.isNotEmpty ? part[0].toUpperCase() + part.substring(1).toUpperCase() : ''
    ).join(' ');  // Split at dot and capitalize each part

    return Stack(
      children: [
        Container(
          height: 100,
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
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Employee Attendance",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    employeeId.isNotEmpty ? 'ID: $employeeId' : 'No Employee ID',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                radius: 30,
                backgroundImage: employeePhoto.isNotEmpty
                    ? NetworkImage(employeePhoto.startsWith('http:')
                        ? employeePhoto.replaceFirst('http:', 'https:')
                        : employeePhoto)
                    : const AssetImage('assets/images/profile_placeholder.png') as ImageProvider,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Add method to initialize geolocator
  void _initializeGeolocator() async {
    await Geolocator.checkPermission();
    await Geolocator.requestPermission();
  }

  // Add method to fetch projects for dropdown
  Future<void> _fetchProjects() async {
    try {
      final projects = await ApiService.fetchProjects();
      setState(() {
        _projectList = List<String>.from(projects.map((project) => project['name']));
      });
    } catch (e) {
      // Initialize with empty list if API call fails
      setState(() {
        _projectList = [];
      });
      print('Error fetching projects: $e');
    }
  }


  Future<void> _scanQRCode() async {
    final scannedData = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerPage()),
    );

    if (scannedData != null) {
      // Assuming scannedData is a JSON string, parse it to extract employeeId
      final Map<String, dynamic> qrData = json.decode(scannedData);
      String employeeId = qrData['employeeId']; // Extract employeeId from the QR code

      // Fetch employee details from backend using only the employeeId
      final response = await ApiService.fetchEmployeeQRCode(employeeId);

      if (response['message'] == 'QR Code not found for this employee.') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR Code not found!')),
        );
        return;
      }

      // Extract workType directly from the API response
      String workType = 'office'; // Default value
      if (response['workType'] != null) {
        // If workType is directly in the response
        workType = response['workType'];
      } else if (response['personalDetails'] != null && response['personalDetails']['workType'] != null) {
        // If workType is nested in personalDetails
        workType = response['personalDetails']['workType'];
      }

      // Ensure only necessary details are taken from the API response
      final employeeData = {
        'personalDetails': {
          'employeeId': response['personalDetails']['employeeId'] ?? 'N/A',
          'employeeImage': response['personalDetails']['employeeImage'] ?? '',
          'designation': response['personalDetails']['designation'] ?? 'N/A',
          'fullName': response['personalDetails']['fullName'] ?? 'N/A',
          'projectName': response['personalDetails']['projectName'] ?? 'N/A',
          'workType': workType, // Use the extracted workType
        },
        'qrCode': response['qrCodeImage'] ?? '',
        'punchIn': response['punchIn'] ?? 'N/A',
        'punchOut': response['punchOut'] ?? 'N/A',
        'status': response['status'] ?? 'N/A',
        'remarks': response['remarks'] ?? 'N/A',
      };

      // Show popup with employee details and an option to submit attendance
      _showEmployeePopup(employeeData);
    }
  }

  void _showEmployeePopup(Map<String, dynamic> employeeData) {
    setState(() {
    });
    // Get the work type from employee data
    String workType = employeeData['personalDetails']['workType'] ?? 'office';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(employeeData['personalDetails']['fullName']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(employeeData['personalDetails']['employeeImage']),
              Text("Employee ID: ${employeeData['personalDetails']['employeeId']}"),
              Text("Designation: ${employeeData['personalDetails']['designation']}"),
              Text("Project: ${employeeData['personalDetails']['projectName']}"),
              Text("Work Type: $workType"),
              const SizedBox(height: 10),

              // For remote employees, show attendance type options
              if (workType == 'remote') ...[
                Text("Select Attendance Type:", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radio<String>(
                      value: 'inhouse',
                      groupValue: _selectedAttendanceType,
                      onChanged: (value) {
                        setState(() {
                          _selectedAttendanceType = value!;
                        });
                      },
                    ),
                    Text('In-House'),
                    SizedBox(width: 20),
                    Radio<String>(
                      value: 'remote',
                      groupValue: _selectedAttendanceType,
                      onChanged: (value) {
                        setState(() {
                          _selectedAttendanceType = value!;
                        });
                      },
                    ),
                    Text('Remote'),
                  ],
                ),
              ],

              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context); // Close popup

                  // For remote employees selecting remote attendance, show purpose options
                  if (workType == 'remote' && _selectedAttendanceType == 'remote') {
                    _showRemoteAttendanceOptions(employeeData);
                  } else {
                    // For office employees or remote employees selecting inhouse
                    _captureAndSubmitAttendance(employeeData['personalDetails']['employeeId']);
                  }
                },
                child: const Text("Submit Attendance"),
              ),
            ],
          ),
        );
      },
    );
  }

  void _captureAndSubmitAttendance(String employeeId) async {
    // Get live location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Check if location is within allowed coordinates for office attendance
    bool isWithinAllowedCoordinates = position.latitude >= 12.96700000 &&
        position.latitude <= 12.99783000 &&
        position.longitude >= 77.58100000 &&
        position.longitude <= 77.62000000;

    // If not within allowed coordinates for office attendance, show error
    if (!isWithinAllowedCoordinates) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You must be within office premises to mark attendance')),
      );
      return;
    }

    // Capture photo using camera
    final XFile? photo = await ImagePicker().pickImage(source: ImageSource.camera);
    if (photo == null) return;

    // Convert photo to Base64
    List<int> imageBytes = await photo.readAsBytes();
    String base64Image = base64Encode(imageBytes);

    // Submit attendance
    final response = await ApiService.submitAttendance(
      employeeId: employeeId,
      photoBase64: "data:image/png;base64,$base64Image",
      latitude: position.latitude,
      longitude: position.longitude,
      attendanceType: 'office', // For office employees
    );

    // Show success or error message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response['message'])),
    );
  }

  // Submit attendance based on selected options
  void _submitRemoteAttendance(String employeeId) async {
    // Validate inputs for remote attendance
    if (_selectedPurpose == 'Site Visit' || _selectedPurpose == 'Client Meeting') {
      if (_selectedProject.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please select a project')),
        );
        return;
      }

      if (_selectedPurpose == 'Client Meeting' && _clientNameController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please enter client name')),
        );
        return;
      }
    } else if (_selectedPurpose == 'New Project Survey' && _projectNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter project name')),
      );
      return;
    } else if (_selectedPurpose == 'Others' && _otherReasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter reason')),
      );
      return;
    }

    // Get location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Capture selfie
    final XFile? selfie = await ImagePicker().pickImage(source: ImageSource.camera);
    if (selfie == null) return;

    // Convert selfie to Base64
    List<int> selfieBytes = await selfie.readAsBytes();
    String selfieBase64 = "data:image/png;base64,${base64Encode(selfieBytes)}";

    // Prepare description based on purpose
    String description = '';
    if (_selectedPurpose == 'Site Visit') {
      description = 'Site Visit to $_selectedProject';
    } else if (_selectedPurpose == 'Client Meeting') {
      description = 'Client Meeting at $_selectedProject with ${_clientNameController.text}';
    } else if (_selectedPurpose == 'New Project Survey') {
      description = 'New Project Survey: ${_projectNameController.text}';
    } else if (_selectedPurpose == 'Field Supervision') {
      description = 'Field Supervision';
    } else if (_selectedPurpose == 'Others') {
      description = _otherReasonController.text;
    }

    // Convert visit photo to Base64 if available
    String? visitPhotoBase64;
    if (_visitPhoto != null) {
      List<int> visitBytes = await _visitPhoto!.readAsBytes();
      visitPhotoBase64 = "data:image/png;base64,${base64Encode(visitBytes)}";
    }

    // Submit attendance
    final response = await ApiService.submitAttendance(
      employeeId: employeeId,
      photoBase64: selfieBase64,
      latitude: position.latitude,
      longitude: position.longitude,
      attendanceType: 'remote',
      purpose: _selectedPurpose,
      description: description,
      visitPhotoBase64: visitPhotoBase64,
    );

    // Show result
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response['message'])),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade100, Colors.blue.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Curved Header
              _buildCurvedHeader(),

              // Main Content
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _scanQRCode,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade800,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.qr_code_scanner,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

 

  // Move these methods inside the class

  // Submit attendance based on selected options
  void _showRemoteAttendanceOptions(Map<String, dynamic> employeeData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Remote Attendance Options'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Employee info
                    Text('Employee: ${employeeData['personalDetails']['fullName']}'),
                    Text('ID: ${employeeData['personalDetails']['employeeId']}'),
                    SizedBox(height: 20),

                    // Purpose selection
                    Text('Purpose:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedPurpose,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedPurpose = newValue!;
                          // Reset fields when purpose changes
                          _selectedProject = '';
                          _clientNameController.clear();
                          _projectNameController.clear();
                          _otherReasonController.clear();
                        });
                      },
                      items: _purposeOptions.map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),

                    // Additional fields based on purpose
                    SizedBox(height: 15),
                    if (_selectedPurpose == 'Site Visit' || _selectedPurpose == 'Client Meeting') ...[
                      Text('Select Project:', style: TextStyle(fontWeight: FontWeight.bold)),
                      DropdownButton<String>(
                        isExpanded: true,
                        hint: Text('Select Project'),
                        value: _selectedProject.isEmpty ? null : _selectedProject,
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedProject = newValue!;
                          });
                        },
                        items: _projectList.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),

                      if (_selectedPurpose == 'Client Meeting') ...[
                        SizedBox(height: 10),
                        TextField(
                          controller: _clientNameController,
                          decoration: InputDecoration(
                            labelText: 'Client Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ] else if (_selectedPurpose == 'New Project Survey') ...[
                      TextField(
                        controller: _projectNameController,
                        decoration: InputDecoration(
                          labelText: 'Project Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ] else if (_selectedPurpose == 'Others') ...[
                      TextField(
                        controller: _otherReasonController,
                        decoration: InputDecoration(
                          labelText: 'Reason',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],

                    // Visit photo option
                    SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final XFile? photo = await ImagePicker().pickImage(source: ImageSource.camera);
                        if (photo != null) {
                          setState(() {
                            _visitPhoto = photo;
                          });
                        }
                      },
                      icon: Icon(Icons.camera_alt),
                      label: Text('Capture Visit Photo'),
                    ),
                    if (_visitPhoto != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('Visit photo captured', style: TextStyle(color: Colors.green)),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _submitRemoteAttendance(employeeData['personalDetails']['employeeId']);
                  },
                  child: Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}