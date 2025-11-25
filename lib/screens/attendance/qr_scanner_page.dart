// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:employee_management_app/services/api_service.dart';
import 'package:employee_management_app/screens/attendance/camera_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  bool _isLoading = false;
  final MobileScannerController _scannerController = MobileScannerController();

  // Add these variables for user data
  String userName = '';
  String employeeId = '';
  String employeePhoto = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _fetchEmployeeData(BuildContext context, String employeeId) async {
    setState(() => _isLoading = true);
    String apiUrl = "https://cafm.zenapi.co.in/api/qr-code/$employeeId";

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        Map<String, dynamic> employeeData = jsonDecode(response.body);
        if (employeeData.containsKey('employeeId')) {
          String imageUrl = employeeData['employeeImage'] ?? '';
          if (!imageUrl.startsWith('http') && !imageUrl.startsWith('https://')) {
            imageUrl = 'http://$imageUrl';
          }
          imageUrl = imageUrl.replaceFirst('http://cafm.zenapi.co.in/uploads/', 'https://cafm.zenapi.co.in/uploads/');
          setState(() {
          });
          _showEmployeeBottomSheet(context, employeeData);
        } else {
          _showError(context, "Invalid API Response");
        }
      } else {
        _showError(context, "Failed to fetch data. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      _showError(context, "Error fetching employee data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showEmployeeBottomSheet(BuildContext context, Map<String, dynamic> employeeData) {
    String imageUrl = employeeData['employeeImage'];
    if (!imageUrl.startsWith('http') && !imageUrl.startsWith('https://')) {
      imageUrl = 'http://$imageUrl';
    }
    imageUrl = imageUrl.replaceFirst('http://cafm.zenapi.co.in/uploads/', 'https://cafm.zenapi.co.in/uploads/');

    // Get the work type from employee data
    String workType = employeeData['workType'] ?? 'office';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                spreadRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              
              // Employee image
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue.shade100, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: Icon(Icons.person, size: 60, color: Colors.grey.shade400),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),
              
              // Employee name
              Text(
                employeeData['fullName'],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                ),
                textAlign: TextAlign.center,
              ),
              
              // Employee details
              Container(
                margin: const EdgeInsets.symmetric(vertical: 15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(Icons.badge_outlined, "Employee ID", employeeData['employeeId']),
                    const Divider(height: 15, thickness: 1),
                    _buildDetailRow(Icons.business_outlined, "Project", employeeData['projectName']),
                    const Divider(height: 15, thickness: 1),
                    _buildDetailRow(
                      Icons.location_on_outlined, 
                      "Work Type", 
                      workType.toUpperCase(),
                      valueColor: workType.toLowerCase() == 'remote' ? Colors.orange : Colors.green.shade700,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),
              
              // Attendance type selection for remote employees
              if (workType.toLowerCase() == 'remote')
                Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Select Attendance Type",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildAttendanceOption(
                              context,
                              "In-House",
                              Icons.home_work_outlined,
                              () async {
                                Navigator.pop(context);
                                final XFile? photo = await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => CameraScreen(employeeId: employeeData['employeeId'])),
                                );
                                if (photo != null) {
                                  _captureAndSubmitAttendance(context, employeeData['employeeId'], photo, 'inhouse');
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildAttendanceOption(
                              context,
                              "Remote",
                              Icons.laptop_outlined,
                              () {
                                Navigator.pop(context);
                                _showRemoteAttendanceOptions(context, employeeData);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                // For office employees, show single button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      final XFile? photo = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CameraScreen(employeeId: employeeData['employeeId'])),
                      );
                      if (photo != null) {
                        _captureAndSubmitAttendance(context, employeeData['employeeId'], photo, 'office');
                      }
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Capture Attendance"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4361EE),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? const Color(0xFF2D3142),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceOption(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.05),
              blurRadius: 5,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: const Color(0xFF4361EE),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3142),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }


  // Add this method to show error messages
  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Add this method to capture and submit attendance
    // Add this method to capture and submit attendance
   // Fix the _captureAndSubmitAttendance method
  Future<void> _captureAndSubmitAttendance(
    BuildContext context, 
    String employeeId, 
    XFile photo, 
    String attendanceType
  ) async {
    setState(() => _isLoading = true);
    
    try {
      // Get current location
      Position position = await _getCurrentLocation();
      
      // Convert image to base64
      List<int> imageBytes = await photo.readAsBytes();
      String base64Image = "data:image/png;base64,${base64Encode(imageBytes)}";
      
      // Submit attendance with named parameters - convert String to double for coordinates
      final response = await ApiService.submitAttendance(
        employeeId: employeeId,
        photoBase64: base64Image,
        latitude: position.latitude,
        longitude: position.longitude,
        attendanceType: attendanceType,
      );
      
      if (response['success'] == true) {
        _showSuccessMessage(context, "Attendance recorded successfully");
      } else {
        _showError(context, response['message'] ?? "Failed to record attendance");
      }
    } catch (e) {
      _showError(context, "Error recording attendance: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
     // Fix the _submitRemoteAttendance method to use existing API methods
  Future<void> _submitRemoteAttendance(
    BuildContext context,
    String employeeId,
    XFile photo,
    String purpose,
    String description,
    String? visitPhoto
  ) async {
    setState(() => _isLoading = true);
    
    try {
      // Get current location
      Position position = await _getCurrentLocation();
      
      // Convert image to base64
      List<int> imageBytes = await photo.readAsBytes();
      String base64Image = "data:image/png;base64,${base64Encode(imageBytes)}";
      
      // Use the existing submitAttendance method with required parameters
      final response = await ApiService.submitAttendance(
        employeeId: employeeId,
        photoBase64: base64Image,
        latitude: position.latitude,
        longitude: position.longitude,
        attendanceType: 'remote',
        // Additional parameters can be passed in the description field as JSON
        description: jsonEncode({
          'purpose': purpose,
          'description': description,
          'visitPhoto': visitPhoto,
        }),
      );
      
      if (response['success'] == true) {
        _showSuccessMessage(context, "Remote attendance recorded successfully");
      } else {
        _showError(context, response['message'] ?? "Failed to record remote attendance");
      }
    } catch (e) {
      _showError(context, "Error recording remote attendance: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }
 
  // Helper method to show success messages
  void _showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  // Helper method to get current location
  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled.';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied.';
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied.';
    }

    // Get the current position
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high
    );
  }
  
  // Add this method for manual entry dialog
  void _showManualEntryDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Enter Employee ID",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: "Employee ID",
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Cancel"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.text.isNotEmpty) {
                          Navigator.pop(context);
                          _fetchEmployeeData(context, controller.text);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4361EE),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text("Submit"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }



  void _showRemoteAttendanceOptions(BuildContext context, Map<String, dynamic> employeeData) {
    String selectedPurpose = 'Site Visit';
    String selectedProject = '';
    final TextEditingController clientNameController = TextEditingController();
    final TextEditingController projectNameController = TextEditingController();
    final TextEditingController otherReasonController = TextEditingController();
    XFile? visitPhoto;
    
    // Define purpose options
    final List<String> purposeOptions = [
      'Site Visit',
      'Client Meeting',
      'New Project Survey',
      'Field Supervision',
      'Others'
    ];
    
    // Create a list to hold projects
    List<String> projectList = [];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Fetch projects inside the StatefulBuilder
            if (projectList.isEmpty) {
              ApiService.fetchProjects().then((projects) {
                // Use setState from the StatefulBuilder
                setState(() {
                  projectList = List<String>.from(
                    projects.map((project) => project['projectName'] ?? 'Unknown Project')
                  );
                });
              }).catchError((e) {
                // Error handling
              });
            }
            
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Remote Attendance',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () => Navigator.pop(context),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // Employee info card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person, color: Colors.blue.shade700),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    employeeData['fullName'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3142),
                                    ),
                                  ),
                                  Text(
                                    'ID: ${employeeData['employeeId']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Purpose selection
                      const Text(
                        'Purpose',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: selectedPurpose,
                          underline: const SizedBox(),
                          icon: const Icon(Icons.arrow_drop_down),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedPurpose = newValue!;
                              // Reset fields when purpose changes
                              selectedProject = '';
                              clientNameController.clear();
                              projectNameController.clear();
                              otherReasonController.clear();
                            });
                          },
                          items: purposeOptions.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Additional fields based on purpose
                      if (selectedPurpose == 'Site Visit' || selectedPurpose == 'Client Meeting') ...[
                        const Text(
                          'Select Project',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: const Text('Select Project'),
                            value: selectedProject.isEmpty ? null : selectedProject,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.arrow_drop_down),
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedProject = newValue!;
                              });
                            },
                            items: projectList.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                          ),
                        ),
                        
                        if (selectedPurpose == 'Client Meeting') ...[
                          const SizedBox(height: 20),
                          const Text(
                            'Client Name',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: clientNameController,
                            decoration: InputDecoration(
                              hintText: 'Enter client name',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                            ),
                          ),
                        ],
                      ] else if (selectedPurpose == 'New Project Survey') ...[
                        const Text(
                          'Project Name',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: projectNameController,
                          decoration: InputDecoration(
                            hintText: 'Enter project name',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                          ),
                        ),
                      ] else if (selectedPurpose == 'Others') ...[
                        const Text(
                          'Reason',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: otherReasonController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter reason',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 20),
                      
                      // Visit photo option
                      const Text(
                        'Visit Photo',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: visitPhoto != null ? Colors.green.shade50 : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: visitPhoto != null ? Colors.green.shade300 : Colors.grey.shade300,
                          ),
                        ),
                        child: InkWell(
                          onTap: () async {
                            final XFile? photo = await ImagePicker().pickImage(source: ImageSource.camera);
                            if (photo != null) {
                              setState(() {
                                visitPhoto = photo;
                              });
                            }
                          },
                          child: Column(
                            children: [
                              Icon(
                                visitPhoto != null ? Icons.check_circle : Icons.camera_alt,
                                size: 30,
                                color: visitPhoto != null ? Colors.green : Colors.grey.shade700,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                visitPhoto != null ? 'Photo Captured' : 'Capture Visit Photo',
                                style: TextStyle(
                                  color: visitPhoto != null ? Colors.green : Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 25),
                      
                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            
                            // Validate inputs
                            String? errorMessage;
                            if (selectedPurpose == 'Site Visit' || selectedPurpose == 'Client Meeting') {
                              if (selectedProject.isEmpty) {
                                errorMessage = 'Please select a project';
                              } else if (selectedPurpose == 'Client Meeting' && clientNameController.text.isEmpty) {
                                errorMessage = 'Please enter client name';
                              }
                            } else if (selectedPurpose == 'New Project Survey' && projectNameController.text.isEmpty) {
                              errorMessage = 'Please enter project name';
                            } else if (selectedPurpose == 'Others' && otherReasonController.text.isEmpty) {
                              errorMessage = 'Please enter reason';
                            }
                            
                            if (errorMessage != null) {
                              _showError(context, errorMessage);
                              return;
                            }
                            
                            // Capture selfie for attendance
                            final XFile? selfie = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => CameraScreen(employeeId: employeeData['employeeId'])),
                            );
                            
                            if (selfie != null) {
                              // Prepare description based on purpose
                              String description = '';
                              if (selectedPurpose == 'Site Visit') {
                                description = 'Site Visit to $selectedProject';
                              } else if (selectedPurpose == 'Client Meeting') {
                                description = 'Client Meeting at $selectedProject with ${clientNameController.text}';
                              } else if (selectedPurpose == 'New Project Survey') {
                                description = 'New Project Survey: ${projectNameController.text}';
                              } else if (selectedPurpose == 'Field Supervision') {
                                description = 'Field Supervision';
                              } else if (selectedPurpose == 'Others') {
                                description = otherReasonController.text;
                              }
                              
                              // Convert visit photo to Base64 if available
                              String? visitPhotoBase64;
                              if (visitPhoto != null) {
                                List<int> visitBytes = await visitPhoto!.readAsBytes();
                                visitPhotoBase64 = "data:image/png;base64,${base64Encode(visitBytes)}";
                              }
                              
                              _submitRemoteAttendance(
                                context, 
                                employeeData['employeeId'], 
                                selfie, 
                                selectedPurpose,
                                description,
                                visitPhotoBase64
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4361EE),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Add this method to load user data
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? '';
      employeeId = prefs.getString('employeeId') ?? '';
      employeePhoto = prefs.getString('employeePhoto') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Format the user name to remove email part and capitalize properly
    String displayName = userName.split('@')[0];  // First split at @
    displayName = displayName.split('.').map((part) => 
      part.isNotEmpty ? part[0].toUpperCase() + part.substring(1).toUpperCase() : ''
    ).join(' ');  // Split at dot and capitalize each part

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
              Stack(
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
                              "Good Morning, $displayName",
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
              ),
              // Rest of the QR scanner content
              Expanded(
                child: Stack(
        children: [
          // Check if running on web
          kIsWeb 
            ? Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Use a placeholder image or handle missing image
                      Image.asset(
                        'assets/images/exozen_logo.png',
                        height: 120,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.qr_code_scanner, size: 100, color: Colors.blue.shade300);
                        },
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "QR Scanner functionality is limited on web",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Please use the mobile app for full features or enter employee ID manually.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Provide a manual entry option for web
                            _showManualEntryDialog(context);
                          },
                          icon: const Icon(Icons.person_search),
                          label: const Text("Enter Employee ID Manually"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4361EE),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              )
            : Stack(
                children: [
                  MobileScanner(
                    controller: _scannerController,
                    onDetect: (BarcodeCapture capture) {
                      for (final barcode in capture.barcodes) {
                        if (barcode.rawValue != null) {
                          try {
                            Map<String, dynamic> qrData = jsonDecode(barcode.rawValue!);
                            if (qrData.containsKey('employeeId')) {
                              _fetchEmployeeData(context, qrData['employeeId']);
                            } else {
                              _showError(context, "Invalid QR Code format");
                            }
                          } catch (e) {
                            _showError(context, "Error decoding QR Code");
                          }
                          break;
                        }
                      }
                    },
                  ),
                  // Overlay with scan area indicator
                  Center(
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  // Bottom instructions panel
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Scan Employee QR Code",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Position the QR code within the frame to scan",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildFeatureItem(Icons.flash_on, "Flash"),
                              _buildFeatureItem(Icons.flip_camera_ios, "Flip Camera"),
                              _buildFeatureItem(Icons.person_add, "Manual Entry"),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        if (label == "Flash") {
          _scannerController.toggleTorch();
        } else if (label == "Flip Camera") {
          _scannerController.switchCamera();
        } else if (label == "Manual Entry") {
          _showManualEntryDialog(context);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF4361EE), size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // Add this method for web manual entry with improved UI
}
