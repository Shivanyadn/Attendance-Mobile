// ignore_for_file: deprecated_member_use, curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
// Add this import for RenderEditable
import 'package:employee_management_app/services/api_service.dart';
import 'package:flutter/services.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> with SingleTickerProviderStateMixin {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String selectedRole = "User"; // Default role
  final List<String> roles = ["User", "Manager", "HR", "Admin", "SuperAdmin"]; // Removed Manager
  final List<String> projects = [
    'Hoysala Habitat', 'UST', 'Bizongo', 'L&T Phase 1', 'NR Orchid Gardenia',
    'Jain Heights East Parade', 'JC Pro Academy', 'Zetwork', 
    'Shapoorji Pallonji Pask West', 'Kolte Patil I Towers', 'Ultimate Signature',
    'Dream Craft/QuantumLeaf', 'Hanto', 'Kolte Patil Mirabilis', 
    'Kolte Patil Raaga', 'Rico Winery Pvt Ltd', 'Mana Foundation',
    'Salarpuria Sattva Northland', 'L&T FMS', 'L&T Security', 'BIEC',
    'Whilising Wood', 'BCD Travels', 'Arvind', 'Exozen','Others'
  ];
  List<String> selectedProjects = [];

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  int _currentStep = 0;
  final int _totalSteps = 3;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn)
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut)
    );
    
    _animationController.forward();
    
    // Add listeners to controllers for progress updates
    nameController.addListener(_updateProgress);
    emailController.addListener(_updateProgress);
    passwordController.addListener(_updateProgress);
  }

  @override
  void dispose() {
    _animationController.dispose();
    nameController.removeListener(_updateProgress);
    emailController.removeListener(_updateProgress);
    passwordController.removeListener(_updateProgress);
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _updateProgress() {
    setState(() {});
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
      _animationController.reset();
      _animationController.forward();
    } else {
      handleRegistration(context);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _animationController.reset();
      _animationController.forward();
    }
  }

  bool _canProceedToNextStep() {
    switch (_currentStep) {
      case 0:
        return nameController.text.isNotEmpty && emailController.text.isNotEmpty;
      case 1:
        return passwordController.text.length >= 6;
      case 2:
        return selectedProjects.isNotEmpty;
      default:
        return false;
    }
  }

  int getMaxProjectSelections() {
    switch (selectedRole) {
      case "User":
        return 1;
      case "Admin":
        return projects.length;
      default:
        return 1;
    }
  }

  Widget buildProjectSelection() {
    if (selectedRole == "Admin") {
      setState(() {
        selectedProjects = ['All Projects'];
      });
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.business_outlined, color: Colors.blue),
            const SizedBox(width: 12),
            Text(
              "All projects accessible", 
              style: TextStyle(fontSize: 14, color: Colors.grey[700])
            ),
          ],
        ),
      );
    }

    return FormField<List<String>>(
      initialValue: selectedProjects,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter at least one project';
        }
        if (selectedRole == "Manager" && (value.length > 5 || value.isEmpty)) {
          return 'Managers must enter between 1 and 5 projects';
        }
        if (selectedRole == "User" && value.length != 1) {
          return 'Users must enter exactly 1 project';
        }
        return null;
      },
      builder: (FormFieldState<List<String>> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectedRole == "User")
              // Single project text field for User role
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: state.hasError ? Colors.red : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Enter project name",
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.business, color: Colors.blue),
                  ),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      setState(() {
                        selectedProjects = [value];
                        state.didChange(selectedProjects);
                      });
                    } else {
                      setState(() {
                        selectedProjects = [];
                        state.didChange(selectedProjects);
                      });
                    }
                  },
                  initialValue: selectedProjects.isNotEmpty ? selectedProjects[0] : "",
                ),
              )
            else
              // Multiple project entry for Manager role
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: state.hasError ? Colors.red : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            decoration: InputDecoration(
                              hintText: "Enter project name",
                              hintStyle: TextStyle(color: Colors.grey[600]),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.business, color: Colors.blue),
                            ),
                            controller: TextEditingController(),
                            onFieldSubmitted: (value) {
                              if (value.isNotEmpty) {
                                if (selectedProjects.length < getMaxProjectSelections()) {
                                  setState(() {
                                    selectedProjects.add(value);
                                    state.didChange(selectedProjects);
                                  });
                                  // Clear the text field after adding
                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    // Get the current text controller
                                    final controller = TextEditingController();
                                    controller.clear();
                                    // Set focus back to the field
                                    FocusScope.of(context).previousFocus();
                                  });
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("You can add maximum ${getMaxProjectSelections()} project(s)")),
                                  );
                                }
                              }
                            },
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.add_circle, color: Colors.blue),
                          onPressed: () {
                            final textField = FocusScope.of(context).focusedChild?.context
                                ?.findAncestorWidgetOfExactType<TextFormField>();
                            if (textField != null) {
                              final value = textField.controller?.text ?? "";
                              if (value.isNotEmpty) {
                                if (selectedProjects.length < getMaxProjectSelections()) {
                                  setState(() {
                                    selectedProjects.add(value);
                                    state.didChange(selectedProjects);
                                    textField.controller?.clear();
                                  });
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("You can add maximum ${getMaxProjectSelections()} project(s)")),
                                  );
                                }
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Display selected projects as chips
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: selectedProjects.map((project) {
                      return Chip(
                        label: Text(
                          project,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue,
                          ),
                        ),
                        backgroundColor: Colors.blue.shade50,
                        deleteIconColor: Colors.blue,
                        onDeleted: () {
                          setState(() {
                            selectedProjects.remove(project);
                            state.didChange(selectedProjects);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> handleRegistration(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final payload = {
        "name": nameController.text,
        "email": emailController.text,
        "password": passwordController.text,
        "role": selectedRole,
        "projects": selectedProjects,
      };

      final response = await ApiService.registerUser(payload);

      if (response['success'] == true) {
        final userName = response['data']['name'];
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration successful! Welcome, $userName")),
        );
        // ignore: use_build_context_synchronously
        Navigator.pushNamed(context, '/');
      } else {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration failed: ${response['message']}")),
        );
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ... existing code ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade100, Colors.blue.shade50],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background design elements
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  height: 200,
                  width: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -80,
                child: Container(
                  height: 300,
                  width: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.withOpacity(0.1),
                  ),
                ),
              ),
              
              // Main content
              Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Header with back button and help
                            Padding(
                              padding: const EdgeInsets.only(top: 10, bottom: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.arrow_back_ios, color: Colors.blue.shade700),
                                    onPressed: () {
                                      if (_currentStep > 0) {
                                        _previousStep();
                                      } else {
                                        Navigator.pop(context);
                                      }
                                    },
                                  ),
                                  Text(
                                    "Step ${_currentStep + 1} of $_totalSteps",
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.help_outline, color: Colors.blue.shade700),
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Need help? Contact support@exozen.in")),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            
                            // Logo and title
                            Hero(
                              tag: 'logo',
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.3),
                                      blurRadius: 15,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/exozen_logo.png',
                                  height: 50,
                                  width: 50,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              "Create Account",
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade800,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Sign up to get started with our services",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Step indicator
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: List.generate(
                                  _totalSteps,
                                  (index) => Expanded(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: index <= _currentStep
                                            ? Colors.blue
                                            : Colors.grey.shade300,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Form Container with step-based content
                            Container(
                              padding: const EdgeInsets.all(24.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 15,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Step-based content
                                    AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 300),
                                      transitionBuilder: (Widget child, Animation<double> animation) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0.1, 0.0),
                                              end: Offset.zero,
                                            ).animate(animation),
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: _buildStepContent(),
                                    ),
                                    
                                    const SizedBox(height: 30),

                                    // Navigation buttons
                                    Row(
                                      children: [
                                        if (_currentStep > 0)
                                          Expanded(
                                            flex: 1,
                                            child: TextButton(
                                              onPressed: _previousStep,
                                              child: Text(
                                                "Back",
                                                style: TextStyle(
                                                  color: Colors.blue.shade700,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        Expanded(
                                          flex: 2,
                                          child: ElevatedButton(
                                            onPressed: _canProceedToNextStep() && !_isLoading
                                                ? _nextStep
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue.shade600,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: _isLoading
                                                ? const SizedBox(
                                                    height: 20,
                                                    width: 20,
                                                    child: CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : Text(
                                                    _currentStep == _totalSteps - 1
                                                        ? "Create Account"
                                                        : "Continue",
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Login link
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pushReplacementNamed(context, '/');
                                },
                                child: RichText(
                                  text: TextSpan(
                                    text: "Already have an account? ",
                                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                    children: const [
                                      TextSpan(
                                        text: "Sign In",
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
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
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return Column(
          key: const ValueKey('step1'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Personal Information",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
            const SizedBox(height: 20),
            // Name field
            TextFormField(
              controller: nameController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
              decoration: InputDecoration(
                labelText: "Full Name",
                prefixIcon: Icon(Icons.person_outline, color: Colors.blue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),

            // Email field
            TextFormField(
              controller: emailController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                    .hasMatch(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              decoration: InputDecoration(
                labelText: "Email Address",
                prefixIcon: Icon(Icons.email_outlined, color: Colors.blue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        );
      case 1:
        return Column(
          key: const ValueKey('step2'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Security",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
            const SizedBox(height: 20),
            // Password field
            TextFormField(
              controller: passwordController,
              obscureText: _obscurePassword,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
              decoration: InputDecoration(
                labelText: "Password",
                prefixIcon: Icon(Icons.lock_outline, color: Colors.blue),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.blue,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            
            // Password strength indicator
            if (passwordController.text.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Password Strength",
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _calculatePasswordStrength(),
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getPasswordStrengthColor(),
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getPasswordStrengthText(),
                    style: TextStyle(
                      color: _getPasswordStrengthColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
          ],
        );
      case 2:
        return Column(
          key: const ValueKey('step3'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Role & Projects",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
            const SizedBox(height: 20),
            
            // Role selection
            Text(
              "Select Your Role",
              style: TextStyle(
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: roles.map((role) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          selectedRole = role;
                          selectedProjects = [];
                          HapticFeedback.lightImpact();
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 110,
                        decoration: BoxDecoration(
                          color: selectedRole == role 
                              ? Colors.blue.shade50 
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selectedRole == role 
                                ? Colors.blue
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                          boxShadow: selectedRole == role
                              ? [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.2),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  )
                                ]
                              : [],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                role == "Admin" 
                                    ? Icons.admin_panel_settings
                                    : role == "Manager" 
                                        ? Icons.manage_accounts
                                        : Icons.person,
                                color: selectedRole == role 
                                    ? Colors.blue
                                    : Colors.grey.shade600,
                                size: 28,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                role,
                                style: TextStyle(
                                  color: selectedRole == role 
                                      ? Colors.blue
                                      : Colors.grey.shade700,
                                  fontWeight: selectedRole == role 
                                      ? FontWeight.bold 
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Project selection
            Text(
              "Select Project${selectedRole == 'User' ? '' : 's'}",
              style: TextStyle(
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            buildProjectSelection(),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // Password strength methods
  double _calculatePasswordStrength() {
    String password = passwordController.text;
    if (password.isEmpty) return 0.0;
    
    double strength = 0.0;
    
    // Length check
    if (password.length >= 8) strength += 0.25;
    else if (password.length >= 6) strength += 0.15;
    
    // Contains uppercase
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.25;
    
    // Contains number
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.25;
    
    // Contains special character
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.25;
    
    return strength;
  }

  Color _getPasswordStrengthColor() {
    double strength = _calculatePasswordStrength();
    
    if (strength < 0.3) return Colors.red;
    if (strength < 0.7) return Colors.orange;
    return Colors.green;
  }

  String _getPasswordStrengthText() {
    double strength = _calculatePasswordStrength();
    
    if (strength < 0.3) return "Weak";
    if (strength < 0.7) return "Medium";
    return "Strong";
  }

  // Helper method to calculate form progress
}