// lib/screens/edit_doctor_screen.dart
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/doctor.dart';

class EditDoctorScreen extends StatefulWidget {
  const EditDoctorScreen({Key? key}) : super(key: key);

  @override
  _EditDoctorScreenState createState() => _EditDoctorScreenState();
}

class _EditDoctorScreenState extends State<EditDoctorScreen> {
  // Color palette
  final Color primaryColor = const Color(0xFFED7D6D); // Coral
  final Color secondaryColor = const Color(0xFF6AB1AB); // Teal
  final Color primaryLight = const Color(0xFFF9E7E5); // Light coral
  final Color secondaryLight = const Color(0xFFD8F0EE); // Light teal
  final Color backgroundColor = const Color(0xFFFAFAFA);
  final Color textColor = const Color(0xFF333333);
  final Color subtleGray = const Color(0xFF666666);
  final Color cardBackground = const Color(0xFFFFFFFF);
  final Color warningColor = const Color(0xFFFF9800);
  final Color warningLight = const Color(0xFFFFF3E0);

  // States
  List<Doctor> _doctors = [];
  Doctor? _selectedDoctor;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isUpdating = false;
  String? _errorMessage;
  String? _successMessage;

  // Form controllers (for editing)
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _feesController = TextEditingController();
  String? _selectedDepartment;
  String? _selectedSpecialist;
  final List<String> _selectedTimeSlots = [];
  final _editFormKey = GlobalKey<FormState>();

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
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    try {
      final doctors = await FirebaseService.getAllDoctors();
      setState(() {
        _doctors = doctors;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load doctors: $e';
        _isLoading = false;
      });
    }
  }

  void _selectDoctorForEdit(Doctor doctor) {
    setState(() {
      _selectedDoctor = doctor;
      _isEditing = true;

      // Fill form with existing doctor data
      _educationController.text = doctor.education;
      _phoneController.text = doctor.phone;
      _feesController.text = doctor.fees.toString();
      _selectedDepartment = doctor.department;
      _selectedSpecialist = doctor.specialist;
      _selectedTimeSlots.clear();
      _selectedTimeSlots.addAll(doctor.timeSlots);

      _errorMessage = null;
      _successMessage = null;
    });
  }

  void _cancelEdit() {
    setState(() {
      _selectedDoctor = null;
      _isEditing = false;
      _clearForm();
      _errorMessage = null;
      _successMessage = null;
    });
  }

  void _clearForm() {
    _educationController.clear();
    _phoneController.clear();
    _feesController.clear();
    _selectedDepartment = null;
    _selectedSpecialist = null;
    _selectedTimeSlots.clear();
  }

  Future<void> _updateDoctor() async {
    if (!_editFormKey.currentState!.validate()) {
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
      _isUpdating = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      // Prepare updated doctor data
      final updatedData = {
        'name': _selectedDoctor!.name, // Name cannot be changed
        'department': _selectedDepartment!,
        'specialist': _selectedSpecialist!,
        'education': _educationController.text.trim(),
        'phone': _phoneController.text.trim(),
        'fees': int.parse(_feesController.text.trim()),
        'timeSlots': _selectedTimeSlots,
        'status': _selectedDoctor!.status, // Keep existing status
      };

      print('🔄 Updating doctor: ${_selectedDoctor!.name} (ID: ${_selectedDoctor!.id})');

      // ACTUAL FIREBASE UPDATE CALL
      final result = await FirebaseService.updateDoctor(_selectedDoctor!.id, updatedData);

      if (result['success'] == true) {
        // Update local list after successful Firebase update
        final updatedDoctor = Doctor(
          id: _selectedDoctor!.id,
          name: _selectedDoctor!.name,
          department: _selectedDepartment!,
          specialist: _selectedSpecialist!,
          education: _educationController.text.trim(),
          phone: _phoneController.text.trim(),
          fees: int.parse(_feesController.text.trim()),
          timeSlots: _selectedTimeSlots,
          status: _selectedDoctor!.status,
          registeredBy: _selectedDoctor!.registeredBy,
          createdAt: _selectedDoctor!.createdAt,
        );

        final index = _doctors.indexWhere((d) => d.id == _selectedDoctor!.id);
        if (index != -1) {
          setState(() {
            _doctors[index] = updatedDoctor;
            _successMessage = '✅ Doctor ${_selectedDoctor!.name} updated successfully!';
            _isUpdating = false;
          });
        }

        // Clear success message after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _successMessage = null;
            });
          }
        });

      } else {
        throw Exception(result['message'] ?? 'Unknown error');
      }

    } catch (e) {
      print('❌ Error updating doctor: $e');
      setState(() {
        _errorMessage = 'Failed to update doctor: ${e.toString().replaceAll('Exception: ', '')}';
        _isUpdating = false;
      });
    }
  }

  String _getInitials(String name) {
    List<String> words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty) {
      return words[0][0].toUpperCase();
    }
    return 'DR';
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return isoDate;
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
      title: Text(
        _isEditing ? 'Edit Doctor' : 'Select Doctor to Edit',
        style: const TextStyle(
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
          icon: Icon(
            _isEditing ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_ios_new_rounded,
            size: 20,
          ),
          onPressed: () {
            if (_isEditing) {
              _cancelEdit();
            } else {
              Navigator.pop(context);
            }
          },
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
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage != null && !_isEditing) {
      return _buildErrorState();
    }

    if (_doctors.isEmpty && !_isEditing) {
      return _buildEmptyState();
    }

    if (_isEditing && _selectedDoctor != null) {
      return _buildEditForm();
    }

    return _buildDoctorList();
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: secondaryColor),
          const SizedBox(height: 20),
          Text(
            'Loading doctors...',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: primaryColor, size: 64),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: warningLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: warningColor.withOpacity(0.2)),
              ),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: warningColor,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchDoctors,
              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: primaryLight,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: primaryColor.withOpacity(0.3), width: 2),
              ),
              child: Icon(Icons.person_search_rounded, color: primaryColor, size: 50),
            ),
            const SizedBox(height: 24),
            Text(
              'No Doctors Found',
              style: TextStyle(
                color: textColor,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: secondaryLight,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: secondaryColor.withOpacity(0.2)),
              ),
              child: Text(
                'Register doctors first to edit them',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: subtleGray,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorList() {
    return RefreshIndicator(
      onRefresh: _fetchDoctors,
      backgroundColor: secondaryColor,
      color: Colors.white,
      child: Container(
        color: backgroundColor,
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 100),
          itemCount: _doctors.length,
          itemBuilder: (context, index) {
            return _buildDoctorCard(_doctors[index]);
          },
        ),
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    // Add "Dr." prefix to name if not already present
    String displayName = doctor.name;
    if (!displayName.toLowerCase().startsWith('dr.')) {
      displayName = 'Dr. $displayName';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        elevation: 1,
        color: cardBackground,
        child: InkWell(
          onTap: () => _selectDoctorForEdit(doctor),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Doctor Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: secondaryLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: secondaryColor.withOpacity(0.3), width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(displayName),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: secondaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Doctor Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(
                              maxWidth: 60,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: secondaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: secondaryColor.withOpacity(0.3)),
                            ),
                            child: Text(
                              'EDIT',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: secondaryColor,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Department
                      Row(
                        children: [
                          Icon(
                            Icons.medical_services_rounded,
                            color: secondaryColor,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              doctor.department,
                              style: TextStyle(
                                fontSize: 13,
                                color: textColor,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Specialist
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: primaryColor,
                            size: 12,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              doctor.specialist,
                              style: TextStyle(
                                fontSize: 12,
                                color: subtleGray,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Fees and Phone
                      Row(
                        children: [
                          // Fees
                          Container(
                            constraints: const BoxConstraints(
                              maxWidth: 80,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: secondaryColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Rs ${doctor.fees}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Phone
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.phone_rounded,
                                  color: primaryColor,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    doctor.phone,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: textColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            // Selected Doctor Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: secondaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: secondaryColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: secondaryColor.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text(
                        _getInitials('Dr. ${_selectedDoctor!.name}'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: secondaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${_selectedDoctor!.name}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Editing doctor details',
                          style: TextStyle(
                            fontSize: 12,
                            color: subtleGray,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Note: Doctor name cannot be changed',
                          style: TextStyle(
                            fontSize: 11,
                            color: primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Edit Form Card
            Container(
              decoration: BoxDecoration(
                color: cardBackground,
                borderRadius: BorderRadius.circular(16),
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
                  key: _editFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Error/Success Messages
                      if (_errorMessage != null) _buildEditErrorMessage(),
                      if (_successMessage != null) _buildEditSuccessMessage(),
                      if (_errorMessage != null || _successMessage != null)
                        const SizedBox(height: 16),

                      // Department Dropdown
                      _buildEditDropdownWithLabel(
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

                      // Specialist Dropdown
                      if (_selectedDepartment != null) ...[
                        _buildEditDropdownWithLabel(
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
                      _buildEditTextFieldWithLabel(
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
                            child: _buildEditTextFieldWithLabel(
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
                            child: _buildEditTextFieldWithLabel(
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
                      _buildEditTimeSlotsSection(),
                      const SizedBox(height: 28),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: _buildCancelButton(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildUpdateButton(),
                          ),
                        ],
                      ),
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

  Widget _buildEditErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE8E6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD32F2F).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: const Color(0xFFD32F2F), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: Color(0xFFD32F2F),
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

  Widget _buildEditSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: const Color(0xFF4CAF50), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _successMessage!,
              style: const TextStyle(
                color: Color(0xFF4CAF50),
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

  Widget _buildEditTextFieldWithLabel({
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

  Widget _buildEditDropdownWithLabel({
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

  Widget _buildEditTimeSlotsSection() {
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

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isUpdating ? null : _cancelEdit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade100,
          foregroundColor: subtleGray,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cancel_rounded, size: 18),
            const SizedBox(width: 8),
            const Text(
              'CANCEL',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isUpdating ? null : _updateDoctor,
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
            if (_isUpdating)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(Icons.save_rounded, size: 18),
            const SizedBox(width: 8),
            Text(
              _isUpdating ? 'UPDATING...' : 'UPDATE',
              style: const TextStyle(
                fontSize: 14,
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
}