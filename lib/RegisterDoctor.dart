// lib/screens/register_doctor_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class RegisterDoctorScreen extends StatefulWidget {
  const RegisterDoctorScreen({Key? key}) : super(key: key);

  @override
  _RegisterDoctorScreenState createState() => _RegisterDoctorScreenState();
}

class _RegisterDoctorScreenState extends State<RegisterDoctorScreen> {
  final _formKey = GlobalKey<FormState>();

  // Color palette
  final Color primaryColor = const Color(0xFFED7D6D); // Coral
  final Color secondaryColor = const Color(0xFF6AB1AB); // Teal
  final Color primaryLight = const Color(0xFFF9E7E5); // Light coral
  final Color secondaryLight = const Color(0xFFD8F0EE); // Light teal
  final Color backgroundColor = const Color(0xFFFAFAFA);
  final Color textColor = const Color(0xFF333333);
  final Color subtleGray = const Color(0xFF666666);
  final Color cardBackground = const Color(0xFFFFFFFF);
  final Color successColor = const Color(0xFF4CAF50);
  final Color successLight = const Color(0xFFE8F5E9);
  final Color errorColor = const Color(0xFFD32F2F);
  final Color errorLight = const Color(0xFFFEE8E6);

  // Form controllers
  final _nameController = TextEditingController();
  final _educationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _feesController = TextEditingController();

  // Dropdown values
  String? _selectedDepartment;
  String? _selectedSpecialist;
  final List<String> _selectedTimeSlots = [];

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Department and specialist mapping
  final Map<String, List<String>> _departmentSpecialists = {
    'Neurology': [
      'Neurologist',
      'Neurosurgeon',
      'Pediatric Neurologist',
      'Epileptologist',
      'Movement Disorder Specialist'
    ],
    'Cardiology': [
      'Cardiologist',
      'Cardiac Surgeon',
      'Interventional Cardiologist',
      'Electrophysiologist',
      'Pediatric Cardiologist'
    ],
    'Orthopedics': [
      'Orthopedic Surgeon',
      'Sports Medicine Specialist',
      'Spine Specialist',
      'Hand Surgeon',
      'Joint Replacement Specialist'
    ],
    'Pediatrics': [
      'Pediatrician',
      'Neonatologist',
      'Pediatric Cardiologist',
      'Pediatric Neurologist',
      'Pediatric Surgeon'
    ],
    'Dermatology': [
      'Dermatologist',
      'Cosmetic Dermatologist',
      'Pediatric Dermatologist',
      'Dermatopathologist'
    ],
    'Oncology': [
      'Medical Oncologist',
      'Radiation Oncologist',
      'Surgical Oncologist',
      'Pediatric Oncologist'
    ],
  };

  // Available time slots
  final List<String> _timeSlots = [
    '09:00 AM - 10:00 AM',
    '10:00 AM - 11:00 AM',
    '11:00 AM - 12:00 PM',
    '12:00 PM - 01:00 PM',
    '02:00 PM - 03:00 PM',
    '03:00 PM - 04:00 PM',
    '04:00 PM - 05:00 PM',
    '05:00 PM - 06:00 PM',
    '06:00 PM - 07:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _checkAdminLogin();
  }

  Future<void> _checkAdminLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = await FirebaseService.isAdminLoggedIn();

    if (!isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please login as admin first'),
            backgroundColor: primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
        Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Register Doctor',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      backgroundColor: secondaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            // Header Card
            _buildHeaderCard(),
            const SizedBox(height: 20),

            // Form Card
            Container(
              decoration: BoxDecoration(
                color: cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Error/Success Messages
                      if (_errorMessage != null) _buildErrorMessage(),
                      if (_successMessage != null) _buildSuccessMessage(),
                      if (_errorMessage != null || _successMessage != null)
                        const SizedBox(height: 16),

                      // Doctor Name
                      _buildTextFieldWithLabel(
                        label: 'Doctor Full Name',
                        hintText: 'Dr. John Smith',
                        controller: _nameController,
                        icon: Icons.person_outline_rounded,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter doctor name';
                          }
                          if (value.length < 3) {
                            return 'Name must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Department Dropdown
                      _buildDropdownWithLabel(
                        label: 'Department',
                        value: _selectedDepartment,
                        hintText: 'Select Department',
                        items: _departmentSpecialists.keys.toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedDepartment = newValue;
                            _selectedSpecialist = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Specialist Dropdown (only shows when department selected)
                      if (_selectedDepartment != null) ...[
                        _buildDropdownWithLabel(
                          label: 'Specialist',
                          value: _selectedSpecialist,
                          hintText: 'Select Specialist',
                          items: _departmentSpecialists[_selectedDepartment] ?? [],
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedSpecialist = newValue;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Education
                      _buildTextFieldWithLabel(
                        label: 'Education & Qualifications',
                        hintText: 'MBBS, FCPS, MD etc.',
                        controller: _educationController,
                        icon: Icons.school_rounded,
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter education details';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Phone Number and Fees in a row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTextFieldWithLabel(
                              label: 'Phone Number',
                              hintText: '03001234567',
                              controller: _phoneController,
                              icon: Icons.phone_rounded,
                              keyboardType: TextInputType.phone,
                              validator: _validatePakistaniPhone,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextFieldWithLabel(
                              label: 'Consultation Fees',
                              hintText: '1500',
                              controller: _feesController,
                              icon: Icons.currency_rupee_rounded,
                              keyboardType: TextInputType.number,
                              prefixText: 'Rs ',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter fees';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Valid number';
                                }
                                if (int.parse(value) < 500) {
                                  return 'Min Rs 500';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Time Slots Section
                      _buildTimeSlotsSection(),
                      const SizedBox(height: 28),

                      // Register Button
                      _buildRegisterButton(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: secondaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: secondaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: secondaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Register New Doctor',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add a new doctor to the Slotly system',
                  style: TextStyle(
                    fontSize: 13,
                    color: subtleGray,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: errorLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: errorColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: errorColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(
                color: errorColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: successLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: successColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: successColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _successMessage!,
              style: TextStyle(
                color: successColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldWithLabel({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? prefixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: subtleGray.withOpacity(0.7),
                fontSize: 14,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.only(left: 12, right: 8),
                child: Icon(icon, color: secondaryColor, size: 20),
              ),
              prefixText: prefixText,
              prefixStyle: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: secondaryColor, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor, width: 1),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              isDense: true,
            ),
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownWithLabel({
    required String label,
    required String? value,
    required String hintText,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: secondaryColor, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              isDense: true,
            ),
            icon: Icon(Icons.arrow_drop_down_rounded, color: secondaryColor, size: 22),
            hint: Text(
              hintText,
              style: TextStyle(
                color: subtleGray.withOpacity(0.7),
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: onChanged,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSlotsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.access_time_rounded, color: secondaryColor, size: 18),
            const SizedBox(width: 8),
            Text(
              'Available Time Slots',
              style: TextStyle(
                fontSize: 15,
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Select at least one time slot',
          style: TextStyle(
            fontSize: 12,
            color: subtleGray,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _timeSlots.map((slot) {
            final isSelected = _selectedTimeSlots.contains(slot);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedTimeSlots.remove(slot);
                  } else {
                    _selectedTimeSlots.add(slot);
                  }
                });
              },
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.42,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? secondaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? secondaryColor : Colors.grey.shade200,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: isSelected ? Colors.white : subtleGray,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          slot,
                          style: TextStyle(
                            color: isSelected ? Colors.white : textColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (_selectedTimeSlots.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: primaryColor, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Please select at least one time slot',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _registerDoctor,
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(Icons.person_add_alt_1_rounded, size: 20),
            const SizedBox(width: 10),
            Text(
              _isLoading ? 'REGISTERING...' : 'REGISTER DOCTOR',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _validatePakistaniPhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter phone number';
    }

    final phoneRegex = RegExp(r'^(\+92|0)?3[0-9]{9}$');
    final cleanedPhone = value.replaceAll(RegExp(r'[\s\-]+'), '');

    if (!phoneRegex.hasMatch(cleanedPhone)) {
      return 'Please enter valid Pakistani phone number';
    }
    return null;
  }

  Future<void> _registerDoctor() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDepartment == null) {
      setState(() {
        _errorMessage = 'Please select a department';
        _successMessage = null;
      });
      return;
    }

    if (_selectedSpecialist == null) {
      setState(() {
        _errorMessage = 'Please select a specialist';
        _successMessage = null;
      });
      return;
    }

    if (_selectedTimeSlots.isEmpty) {
      setState(() {
        _errorMessage = 'Please select at least one time slot';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final doctorData = {
        'name': _nameController.text.trim(),
        'department': _selectedDepartment!,
        'specialist': _selectedSpecialist!,
        'education': _educationController.text.trim(),
        'phone': _phoneController.text.trim(),
        'fees': int.parse(_feesController.text.trim()),
        'timeSlots': _selectedTimeSlots,
        'createdAt': DateTime.now().toIso8601String(),
        'status': 'active',
      };

      print('🔄 Registering doctor: ${doctorData['name']}');

      // ACTUAL FIREBASE SAVE
      final result = await FirebaseService.registerDoctor(doctorData);

      if (result['success'] == true) {
        setState(() {
          _successMessage = '✅ Doctor ${doctorData['name']} registered successfully!\nDoctor ID: ${result['doctorId']}';
          _isLoading = false;
        });

        // Clear form
        _clearForm();

      } else {
        throw Exception(result['message'] ?? 'Unknown error');
      }

    } catch (e) {
      print('❌ Error registering doctor: $e');
      setState(() {
        _errorMessage = 'Failed to register doctor: ${e.toString().replaceAll('Exception: ', '')}';
        _isLoading = false;
      });
    }
  }

  void _clearForm() {
    _nameController.clear();
    _educationController.clear();
    _phoneController.clear();
    _feesController.clear();
    setState(() {
      _selectedDepartment = null;
      _selectedSpecialist = null;
      _selectedTimeSlots.clear();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _educationController.dispose();
    _phoneController.dispose();
    _feesController.dispose();
    super.dispose();
  }
}