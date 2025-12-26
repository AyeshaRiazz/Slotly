// lib/screens/delete_doctor_screen.dart
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/doctor.dart';

class DeleteDoctorScreen extends StatefulWidget {
  const DeleteDoctorScreen({Key? key}) : super(key: key);

  @override
  _DeleteDoctorScreenState createState() => _DeleteDoctorScreenState();
}

class _DeleteDoctorScreenState extends State<DeleteDoctorScreen> {
  // Color palette
  final Color primaryColor = const Color(0xFFED7D6D); // Coral
  final Color secondaryColor = const Color(0xFF6AB1AB); // Teal
  final Color primaryLight = const Color(0xFFF9E7E5); // Light coral
  final Color secondaryLight = const Color(0xFFD8F0EE); // Light teal
  final Color backgroundColor = const Color(0xFFFAFAFA);
  final Color textColor = const Color(0xFF333333);
  final Color subtleGray = const Color(0xFF666666);
  final Color cardBackground = const Color(0xFFFFFFFF);
  final Color dangerColor = const Color(0xFFE53935); // Red for delete
  final Color dangerLight = const Color(0xFFFCE4E5); // Light red
  final Color warningColor = const Color(0xFFFF9800);
  final Color warningLight = const Color(0xFFFFF3E0);

  List<Doctor> _doctors = [];
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _errorMessage;
  String? _successMessage;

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

  Future<void> _showDeleteConfirmation(Doctor doctor) async {
    // Add "Dr." prefix to name if not already present
    String displayName = doctor.name;
    if (!displayName.toLowerCase().startsWith('dr.')) {
      displayName = 'Dr. $displayName';
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: dangerColor, size: 28),
              const SizedBox(width: 12),
              Text(
                'Delete Doctor',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to delete this doctor?',
                style: TextStyle(
                  fontSize: 15,
                  color: subtleGray,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: secondaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: secondaryColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: secondaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: secondaryColor.withOpacity(0.3)),
                      ),
                      child: Center(
                        child: Text(
                          _getInitials(displayName),
                          style: TextStyle(
                            fontSize: 16,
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
                            displayName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doctor.department,
                            style: TextStyle(
                              fontSize: 13,
                              color: subtleGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This action cannot be undone.',
                style: TextStyle(
                  fontSize: 13,
                  color: dangerColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(
                foregroundColor: subtleGray,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                'DELETE',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _deleteDoctor(doctor);
    }
  }

  Future<void> _deleteDoctor(Doctor doctor) async {
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      // Add "Dr." prefix to name if not already present
      String displayName = doctor.name;
      if (!displayName.toLowerCase().startsWith('dr.')) {
        displayName = 'Dr. $displayName';
      }

      print('🗑️ Deleting doctor: ${doctor.name}');

      // ACTUAL FIREBASE DELETE CALL
      final result = await FirebaseService.deleteDoctor(doctor.id);

      if (result['success'] == true) {
        // Remove from local list only after successful Firebase deletion
        setState(() {
          _doctors.removeWhere((d) => d.id == doctor.id);
          _successMessage = '✅ $displayName has been deleted successfully!';
          _isDeleting = false;
        });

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
      print('❌ Error deleting doctor: $e');
      setState(() {
        _errorMessage = 'Failed to delete doctor: ${e.toString().replaceAll('Exception: ', '')}';
        _isDeleting = false;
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
        'Delete Doctor',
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
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_doctors.isEmpty) {
      return _buildEmptyState();
    }

    return Stack(
      children: [
        RefreshIndicator(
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
        ),
        // Success/Error messages overlay
        if (_successMessage != null || _errorMessage != null)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: _buildMessageOverlay(),
          ),
      ],
    );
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
                'There are no doctors to delete',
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

  Widget _buildMessageOverlay() {
    final isSuccess = _successMessage != null;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSuccess ? const Color(0xFFE8F5E9) : dangerLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSuccess ? const Color(0xFF4CAF50).withOpacity(0.2) : dangerColor.withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color: isSuccess ? const Color(0xFF4CAF50) : dangerColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isSuccess ? _successMessage! : _errorMessage!,
                style: TextStyle(
                  color: isSuccess ? const Color(0xFF2E7D32) : dangerColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _successMessage = null;
                  _errorMessage = null;
                });
              },
              icon: Icon(Icons.close_rounded, size: 18, color: isSuccess ? const Color(0xFF2E7D32) : dangerColor),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            ),
          ],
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
        child: Padding(
          padding: const EdgeInsets.all(12),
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
              const SizedBox(width: 8),

              // Delete Button
              if (!_isDeleting)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: dangerLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: dangerColor.withOpacity(0.3)),
                  ),
                  child: IconButton(
                    onPressed: () => _showDeleteConfirmation(doctor),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: dangerColor,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: 'Delete doctor',
                  ),
                ),
              if (_isDeleting)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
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
}