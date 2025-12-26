import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firebase_service.dart';
import '../models/doctor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({Key? key}) : super(key: key);

  @override
  _BookAppointmentScreenState createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final Color primaryColor = Color(0xFFED7D6D);
  final Color secondaryColor = Color(0xFF6AB1AB);
  final Color backgroundColor = Color(0xFFFAFAFA);
  final Color textColor = Color(0xFF333333);
  final Color subtleGray = Color(0xFF666666);
  final Color cardColor = Colors.white;

  List<Doctor> _doctors = [];
  bool _isLoading = true;
  String _errorMessage = '';
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      print('🔄 Loading doctors from Firebase...');
      final doctors = await FirebaseService.getAvailableDoctors();

      print('✅ Loaded ${doctors.length} doctors from Firebase');

      setState(() {
        _doctors = doctors;
        _isLoading = false;
      });

    } catch (e) {
      print('❌ Error loading doctors: $e');
      setState(() {
        _errorMessage = 'Failed to load doctors. Please check your connection.';
        _isLoading = false;
      });
    }
  }

  void _showDoctorDetails(Doctor doctor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: secondaryColor.withOpacity(0.1),
              ),
              child: Icon(Icons.person, color: secondaryColor),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Dr. ${doctor.name}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              doctor.specialist,
              style: TextStyle(
                color: secondaryColor,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              doctor.department,
              style: TextStyle(
                color: subtleGray,
              ),
            ),
            SizedBox(height: 16),
            Divider(),
            SizedBox(height: 12),
            _buildDetailRow('Education', doctor.education, Icons.school),
            _buildDetailRow('Fees', '\$${doctor.fees}', Icons.attach_money),
            _buildDetailRow('Contact', doctor.phone, Icons.phone),
            _buildDetailRow('Status', doctor.status == 'active' ? 'Available' : 'Busy',
                doctor.status == 'active' ? Icons.check_circle : Icons.schedule),
            SizedBox(height: 16),
            Text(
              'Available Time Slots:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: doctor.timeSlots.map((slot) {
                return Chip(
                  label: Text(slot),
                  backgroundColor: cardColor,
                  labelStyle: TextStyle(
                    color: secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: secondaryColor.withOpacity(0.3)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CLOSE'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showBookingDialog(doctor);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: secondaryColor,
              foregroundColor: Colors.white
            ),
            child: Text('BOOK NOW'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: subtleGray),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: subtleGray,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(Doctor doctor) {
    String? selectedDate;
    String? selectedTime;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text('Book Appointment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dr. ${doctor.name}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    Text(
                      doctor.department,
                      style: TextStyle(color: subtleGray),
                    ),
                    SizedBox(height: 20),

                    // Date Selection
                    Text('Select Date:', style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final selected = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(Duration(days: 30)),
                        );
                        if (selected != null) {
                          setState(() {
                            selectedDate = DateFormat('yyyy-MM-dd').format(selected);
                            selectedTime = null; // Reset time when date changes
                          });
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, color: secondaryColor),
                            SizedBox(width: 10),
                            Text(
                              selectedDate ?? 'Choose a date',
                              style: TextStyle(
                                color: selectedDate == null ? subtleGray : textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 16),

                    // Time Selection
                    if (selectedDate != null) ...[
                      Text('Select Time Slot:', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: doctor.timeSlots.map((slot) {
                          final isSelected = selectedTime == slot;
                          return ChoiceChip(
                            label: Text(slot),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                selectedTime = selected ? slot : null;
                              });
                            },
                            backgroundColor: cardColor,
                            selectedColor: secondaryColor.withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: isSelected ? secondaryColor : textColor,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: isSelected ? secondaryColor : Colors.grey.shade300,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: selectedDate != null && selectedTime != null && !_isBooking
                      ? () {
                    Navigator.pop(context);
                    _bookAppointment(doctor, selectedDate!, selectedTime!);
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    disabledBackgroundColor: secondaryColor.withOpacity(0.5),
                  ),
                  child: _isBooking
                      ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : Text('BOOK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSuccessModal(String doctorName, String date, String time) {
    final formattedDate = DateFormat('EEEE, MMMM dd, yyyy').format(DateTime.parse(date));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: secondaryColor.withOpacity(0.1),
                  border: Border.all(color: secondaryColor, width: 2),
                ),
                child: Icon(
                  Icons.check_circle,
                  color: secondaryColor,
                  size: 48,
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Appointment Confirmed!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'Your appointment has been successfully booked.',
                style: TextStyle(
                  fontSize: 16,
                  color: subtleGray,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.medical_services, color: secondaryColor, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Dr. $doctorName',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, color: secondaryColor, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: subtleGray,
                                ),
                              ),
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.access_time, color: secondaryColor, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Time',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: subtleGray,
                                ),
                              ),
                              Text(
                                time,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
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
              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close success modal
                    Navigator.pop(context); // Go back to dashboard
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'GO TO DASHBOARD',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close success modal
                  // Stay on same screen to book another appointment
                  _loadDoctors();
                },
                child: Text(
                  'BOOK ANOTHER APPOINTMENT',
                  style: TextStyle(
                    color: secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _bookAppointment(Doctor doctor, String date, String time) async {
    try {
      setState(() => _isBooking = true);

      final prefs = await SharedPreferences.getInstance();
      final patientId = prefs.getString('patient_id') ?? '';
      final patientName = prefs.getString('patient_name') ?? 'Patient';

      if (patientId.isEmpty) {
        throw Exception('Please login again to book appointment');
      }

      print('🔄 Booking appointment...');
      print('Patient ID: $patientId');
      print('Doctor: ${doctor.name} ($date at $time)');

      final result = await FirebaseService.bookAppointment(
        patientId: patientId,
        patientName: patientName,
        doctorId: doctor.id,
        doctorName: doctor.name,
        department: doctor.department,
        date: date,
        time: time,
      );

      if (result['success'] == true) {
        // Show success modal instead of snackbar
        _showSuccessModal(doctor.name, date, time);

        // Refresh doctors list
        _loadDoctors();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to book appointment'),
            backgroundColor: primaryColor,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error booking appointment: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to book appointment: ${e.toString()}'),
          backgroundColor: primaryColor,
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() => _isBooking = false);
    }
  }

  Widget _buildDoctorCard(Doctor doctor) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: secondaryColor.withOpacity(0.1),
                  ),
                  child: Icon(
                    Icons.person,
                    color: secondaryColor,
                    size: 30,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${doctor.department} • ${doctor.specialist}',
                        style: TextStyle(
                          color: subtleGray,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.attach_money, size: 14, color: subtleGray),
                          SizedBox(width: 4),
                          Text(
                            '${doctor.fees}',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 16),
                          Icon(Icons.access_time, size: 14, color: subtleGray),
                          SizedBox(width: 4),
                          Text(
                            '${doctor.timeSlots.length} slots',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showDoctorDetails(doctor),
                    child: Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: secondaryColor),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showBookingDialog(doctor),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: secondaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Book Now'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Book Appointment',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(color: secondaryColor),
      )
          : _errorMessage.isNotEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 60,
                color: primaryColor,
              ),
              SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadDoctors,
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondaryColor,
                ),
                child: Text('RETRY'),
              ),
            ],
          ),
        ),
      )
          : _doctors.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services,
              size: 80,
              color: subtleGray.withOpacity(0.3),
            ),
            SizedBox(height: 16),
            Text(
              'No doctors available',
              style: TextStyle(
                fontSize: 18,
                color: subtleGray,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please check back later',
              style: TextStyle(color: subtleGray),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadDoctors,
              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
              ),
              child: Text('REFRESH'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadDoctors,
        color: secondaryColor,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: secondaryColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: secondaryColor),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_doctors.length} doctors available',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Select a doctor to book an appointment',
                            style: TextStyle(
                              color: subtleGray,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              ..._doctors.map((doctor) => _buildDoctorCard(doctor)).toList(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}