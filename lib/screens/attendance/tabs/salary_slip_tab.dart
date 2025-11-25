// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:employee_management_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SalarySlipTab extends StatefulWidget {
  const SalarySlipTab({super.key});

  @override
  State<SalarySlipTab> createState() => _SalarySlipTabState();
}

class _SalarySlipTabState extends State<SalarySlipTab> {
  bool _isPasswordVisible = false;
  bool _isSalaryVisible = false;
  bool _isRangeSelected = false;
  final TextEditingController _passwordController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;
  Map<String, dynamic>? _salaryData;
  String? _employeeId;
  String? _employeeName;
  String? _designation;

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
  }

  Future<void> _loadEmployeeData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _employeeId = prefs.getString('employeeId');
      _employeeName = prefs.getString('employeeName');
      _designation = prefs.getString('designation');
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _isRangeSelected = false;
        _isSalaryVisible = false;
      });
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        _isRangeSelected = true;
        _isSalaryVisible = false;
      });
    }
  }

  void _showPasswordDialog(DateTime? month) async {
    if (_employeeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Employee ID not found. Please login again.")),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Enter Password',
          style: TextStyle(
            color: Colors.blue.shade800,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                color: Colors.blue.shade600,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Map<String, dynamic> result;
              if (_isRangeSelected && _startDate != null && _endDate != null) {
                // Fetch salary history for date range
                result = await ApiService.getSalaryHistory(
                  _employeeId!, // Use stored employee ID
                  DateFormat('yyyy-MM-dd').format(_startDate!),
                  DateFormat('yyyy-MM-dd').format(_endDate!),
                  _passwordController.text,
                );
              } else {
                // Fetch single month salary
                final monthStr = DateFormat('yyyy-MM').format(month!);
                result = await ApiService.getMonthlySalary(
                  _employeeId!, // Use stored employee ID
                  monthStr,
                  _passwordController.text,
                );
              }

              if (result['success'] != false) {
                setState(() {
                  _salaryData = result;
                  _isSalaryVisible = true;
                });
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Failed to fetch salary details'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('View Salary', style: TextStyle(color: Colors.white)),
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
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildDateSelector(),
          const SizedBox(height: 20),
          if (!_isSalaryVisible) 
            _buildLockedView()
          else if (_isRangeSelected) 
            _buildSalaryTable()
          else 
            _buildSalaryDetails(),
          const SizedBox(height: 20),
          if (_isSalaryVisible) _buildDownloadButton(),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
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
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _selectMonth(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_isRangeSelected ? Colors.blue.shade600 : Colors.white,
                    foregroundColor: !_isRangeSelected ? Colors.white : Colors.blue.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.blue.shade600),
                    ),
                  ),
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Single Month'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _selectDateRange(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRangeSelected ? Colors.blue.shade600 : Colors.white,
                    foregroundColor: _isRangeSelected ? Colors.white : Colors.blue.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.blue.shade600),
                    ),
                  ),
                  icon: const Icon(Icons.date_range),
                  label: const Text('Date Range'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isRangeSelected && _startDate != null && _endDate != null)
            Text(
              '${DateFormat('MMM yyyy').format(_startDate!)} - ${DateFormat('MMM yyyy').format(_endDate!)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            )
          else
            Text(
              DateFormat('MMMM yyyy').format(_selectedDate),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLockedView() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          Icon(
            Icons.lock_outline,
            size: 48,
            color: Colors.blue.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Salary Details are Confidential',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter password to view your salary details',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showPasswordDialog(_selectedDate),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.visibility, color: Colors.white),
            label: const Text(
              'View Salary Details',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalaryTable() {
    if (_salaryData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final salaryHistory = _salaryData!['salaryHistory'] as List;
    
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
            'Salary History',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Month')),
                DataColumn(label: Text('Basic')),
                DataColumn(label: Text('HRA')),
                DataColumn(label: Text('Present Days')),
                DataColumn(label: Text('Deductions')),
                DataColumn(label: Text('Net Salary')),
              ],
              rows: salaryHistory.map<DataRow>((salary) {
                final month = DateTime.parse(salary['month'] + '-01');
                return DataRow(
                  cells: [
                    DataCell(Text(DateFormat('MMM yyyy').format(month))),
                    DataCell(Text('₹${salary['earnings']['basicSalary'].toStringAsFixed(2)}')),
                    DataCell(Text('₹${salary['earnings']['hra'].toStringAsFixed(2)}')),
                    DataCell(Text(salary['attendance']['presentDays'].toString())),
                    DataCell(Text('₹${salary['deductions']['total'].toStringAsFixed(2)}')),
                    DataCell(Text('₹${salary['netSalary'].toStringAsFixed(2)}')),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalaryDetails() {
    if (_salaryData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final earnings = _salaryData!['earnings'];
    final attendance = _salaryData!['attendance'];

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
            'Salary Breakdown',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 20),
          _buildSalaryRow('Basic + VDA', '₹${earnings['basicPlusVDA'].toStringAsFixed(2)}'),
          _buildSalaryRow('HRA', '₹${earnings['hra'].toStringAsFixed(2)}'),
          _buildSalaryRow('Conveyance Allowance', '₹${earnings['conveyanceAllowance'].toStringAsFixed(2)}'),
          _buildSalaryRow('Special Allowance', '₹${earnings['specialAllowance'].toStringAsFixed(2)}'),
          _buildSalaryRow('Other Allowance', '₹${earnings['otherAllowance'].toStringAsFixed(2)}'),
          if (earnings['otAmount'] > 0)
            _buildSalaryRow('Overtime Amount', '₹${earnings['otAmount'].toStringAsFixed(2)}'),
          const Divider(height: 32),
          _buildSalaryRow('Total Earnings', '₹${earnings['totalEarnings'].toStringAsFixed(2)}', isTotal: true),
          const SizedBox(height: 16),
          Text(
            'Attendance Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 12),
          _buildSalaryRow('Working Days', attendance['workingDays'].toString()),
          _buildSalaryRow('Present Days', attendance['presentDays'].toString()),
          _buildSalaryRow('Absent Days', attendance['absentDays'].toString()),
          if (attendance['halfDays'] > 0)
            _buildSalaryRow('Half Days', attendance['halfDays'].toString()),
          if (attendance['otDays'] > 0)
            _buildSalaryRow('Overtime Days', attendance['otDays'].toString()),
          const SizedBox(height: 16),
          _buildDeductionsSection(),
          const Divider(height: 32),
          _buildSalaryRow('Net Salary', '₹${_salaryData!['netSalary'].toStringAsFixed(2)}', isTotal: true, isNet: true),
        ],
      ),
    );
  }

  Widget _buildDeductionsSection() {
    final deductions = _salaryData!['deductions'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Deductions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.red.shade700,
          ),
        ),
        const SizedBox(height: 12),
        _buildSalaryRow('PF', '₹${deductions['pf'].toStringAsFixed(2)}'),
        _buildSalaryRow('ESI', '₹${deductions['esi'].toStringAsFixed(2)}'),
        _buildSalaryRow('PT', '₹${deductions['pt'].toStringAsFixed(2)}'),
        _buildSalaryRow('Medical Insurance', '₹${deductions['medicalInsurance'].toStringAsFixed(2)}'),
        if (deductions['uniformDeduction'] > 0)
          _buildSalaryRow('Uniform Deduction', '₹${deductions['uniformDeduction'].toStringAsFixed(2)}'),
        if (deductions['roomRent'] > 0)
          _buildSalaryRow('Room Rent', '₹${deductions['roomRent'].toStringAsFixed(2)}'),
        const SizedBox(height: 8),
        _buildSalaryRow('Total Deductions', '₹${deductions['totalDeductions'].toStringAsFixed(2)}', isTotal: true),
      ],
    );
  }

  Future<void> _generateAndDownloadPDF() async {
    final pdf = pw.Document();
    final earnings = _salaryData!['earnings'];
    final deductions = _salaryData!['deductions'];
    final attendance = _salaryData!['attendance'];
  
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue100,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'SALARY SLIP',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          DateFormat('MMMM yyyy').format(_selectedDate),
                          style: const pw.TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Employee ID: ${_employeeId ?? 'N/A'}'),
                        pw.Text(_employeeName ?? 'N/A'),
                        pw.Text(_designation ?? 'N/A'),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
  
              // Earnings Section
              pw.Text(
                'Earnings',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),
              _buildPDFRow('Basic + VDA', '₹${earnings['basicPlusVDA'].toStringAsFixed(2)}'),
              _buildPDFRow('HRA', '₹${earnings['hra'].toStringAsFixed(2)}'),
              _buildPDFRow('Conveyance Allowance', '₹${earnings['conveyanceAllowance'].toStringAsFixed(2)}'),
              _buildPDFRow('Special Allowance', '₹${earnings['specialAllowance'].toStringAsFixed(2)}'),
              _buildPDFRow('Other Allowance', '₹${earnings['otherAllowance'].toStringAsFixed(2)}'),
              if (earnings['otAmount'] > 0)
                _buildPDFRow('Overtime Amount', '₹${earnings['otAmount'].toStringAsFixed(2)}'),
              pw.SizedBox(height: 10),
              _buildPDFRow('Total Earnings', '₹${earnings['totalEarnings'].toStringAsFixed(2)}', isBold: true),
              pw.SizedBox(height: 20),
  
              // Attendance Section
              pw.Text(
                'Attendance Summary',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),
              _buildPDFRow('Working Days', attendance['workingDays'].toString()),
              _buildPDFRow('Present Days', attendance['presentDays'].toString()),
              _buildPDFRow('Absent Days', attendance['absentDays'].toString()),
              if (attendance['halfDays'] > 0)
                _buildPDFRow('Half Days', attendance['halfDays'].toString()),
              if (attendance['otDays'] > 0)
                _buildPDFRow('Overtime Days', attendance['otDays'].toString()),
              pw.SizedBox(height: 20),
  
              // Deductions Section
              pw.Text(
                'Deductions',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(),
              _buildPDFRow('PF', '₹${deductions['pf'].toStringAsFixed(2)}'),
              _buildPDFRow('ESI', '₹${deductions['esi'].toStringAsFixed(2)}'),
              _buildPDFRow('PT', '₹${deductions['pt'].toStringAsFixed(2)}'),
              _buildPDFRow('Medical Insurance', '₹${deductions['medicalInsurance'].toStringAsFixed(2)}'),
              if (deductions['uniformDeduction'] > 0)
                _buildPDFRow('Uniform Deduction', '₹${deductions['uniformDeduction'].toStringAsFixed(2)}'),
              if (deductions['roomRent'] > 0)
                _buildPDFRow('Room Rent', '₹${deductions['roomRent'].toStringAsFixed(2)}'),
              pw.SizedBox(height: 10),
              _buildPDFRow('Total Deductions', '₹${deductions['totalDeductions'].toStringAsFixed(2)}', isBold: true),
              pw.SizedBox(height: 20),
  
              // Net Salary
              pw.Container(
                color: PdfColors.blue50,
                padding: const pw.EdgeInsets.all(10),
                child: _buildPDFRow('Net Salary', '₹${_salaryData!['netSalary'].toStringAsFixed(2)}', isBold: true),
              ),
  
              // Footer
              pw.SizedBox(height: 40),
              pw.Text(
                'This is a computer-generated document. No signature required.',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          );
        },
      ),
    );
  
    // Get the application documents directory
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'salary_slip_${DateFormat('MMM_yyyy').format(_selectedDate)}.pdf';
    final file = File('${directory.path}/$fileName');
  
    // Save the PDF
    await file.writeAsBytes(await pdf.save());
  
    // Open the PDF file
    await OpenFile.open(file.path);
  }

  pw.Widget _buildPDFRow(String label, String amount, {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : null,
            ),
          ),
          pw.Text(
            amount,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: _generateAndDownloadPDF,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: const Icon(Icons.download, color: Colors.white),
        label: const Text(
          'Download Salary Slip',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}

  Widget _buildSalaryRow(String label, String value, {bool isTotal = false, bool isNet = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isNet ? Colors.green.shade700 : Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isNet ? Colors.green.shade700 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }