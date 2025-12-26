import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import 'bookAppointment.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({Key? key}) : super(key: key);

  @override
  _PatientDashboardState createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  // Theme colors
  final Color primaryColor = Color(0xFFED7D6D);
  final Color secondaryColor = Color(0xFF6AB1AB);
  final Color backgroundColor = Color(0xFFFAFAFA);
  final Color textColor = Color(0xFF333333);
  final Color subtleGray = Color(0xFF666666);
  final Color cardColor = Colors.white;

  // State variables
  String _patientName = "Patient";
  String _patientId = "";
  int _upcomingAppointments = 0;
  bool _isLoading = true;
  final String _whatsappNumber = "+923276935970";
  List<Map<String, dynamic>> _allAppointments = [];

  @override
  void initState() {
    super.initState();
    _loadPatientDashboard();
  }

  Future<void> _loadPatientDashboard() async {
    try {
      setState(() => _isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      _patientId = prefs.getString('patient_id') ?? '';
      final patientEmail = prefs.getString('patient_email') ?? '';

      // Get patient name
      if (_patientId.isNotEmpty) {
        try {
          final patientData = await FirebaseService.getPatientById(_patientId);
          _patientName = patientData['fullName'] ?? patientEmail.split('@').first;
        } catch (e) {
          _patientName = patientEmail.split('@').first;
        }
      }

      // Get all appointments
      _allAppointments = await FirebaseService.getPatientAppointments(_patientId);

      // Sort appointments in reverse order (newest first)
      _allAppointments.sort((a, b) {
        final dateA = DateTime.parse(a['date']);
        final dateB = DateTime.parse(b['date']);
        return dateB.compareTo(dateA); // Reverse order
      });

      // Get upcoming appointments count
      final now = DateTime.now();
      _upcomingAppointments = _allAppointments.where((appointment) {
        final appointmentDate = DateTime.parse(appointment['date']);
        return appointmentDate.isAfter(now) && appointment['status'] == 'booked';
      }).length;

      print('📊 Total appointments: ${_allAppointments.length}');
      print('📊 Upcoming appointments: $_upcomingAppointments');

    } catch (e) {
      print('❌ Error loading dashboard: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _launchWhatsApp() async {
    final url = 'https://wa.me/$_whatsappNumber?text=Hello, I have a question about my appointment.';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not launch WhatsApp'),
          backgroundColor: primaryColor,
        ),
      );
    }
  }

  // Show appointments modal
  void _showAppointmentsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'My Appointments',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  Spacer(),
                  Chip(
                    label: Text(
                      '${_allAppointments.length} total',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: secondaryColor,
                  ),
                ],
              ),
            ),

            // Stats Bar
            Container(
              padding: EdgeInsets.all(16),
              color: secondaryColor.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAppointmentStat(_upcomingAppointments, 'Upcoming', primaryColor),
                  _buildAppointmentStat(
                    _allAppointments.where((a) => a['status'] == 'completed').length,
                    'Completed',
                    Color(0xFF4CAF50),
                  ),
                  _buildAppointmentStat(
                    _allAppointments.where((a) => a['status'] == 'cancelled').length,
                    'Cancelled',
                    Color(0xFFF44336),
                  ),
                ],
              ),
            ),

            // Appointments List
            Expanded(
              child: _allAppointments.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 80,
                      color: subtleGray.withOpacity(0.3),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'No Appointments Yet',
                      style: TextStyle(
                        fontSize: 20,
                        color: subtleGray,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Book your first appointment!',
                      style: TextStyle(color: subtleGray),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookAppointmentScreen(),
                          ),
                        ).then((_) => _loadPatientDashboard());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: secondaryColor,
                      ),
                      child: Text('BOOK APPOINTMENT'),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: _allAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = _allAppointments[index];
                  return _buildAppointmentCard(appointment, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentStat(int count, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.1),
            border: Border.all(color: color.withOpacity(0.2), width: 2),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: subtleGray,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment, int index) {
    final date = DateTime.parse(appointment['date']);
    final formattedDate = DateFormat('EEEE, MMM d, yyyy').format(date);
    final time = appointment['time'];
    final status = appointment['status'];
    final doctorName = appointment['doctorName'];
    final department = appointment['department'];
    final appointmentId = appointment['id'];

    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (status) {
      case 'booked':
        statusColor = Color(0xFF2196F3);
        statusIcon = Icons.schedule;
        statusText = 'Booked';
        break;
      case 'completed':
        statusColor = Color(0xFF4CAF50);
        statusIcon = Icons.check_circle;
        statusText = 'Completed';
        break;
      case 'cancelled':
        statusColor = Color(0xFFF44336);
        statusIcon = Icons.cancel;
        statusText = 'Cancelled';
        break;
      default:
        statusColor = subtleGray;
        statusIcon = Icons.pending;
        statusText = 'Pending';
    }

    final isUpcoming = date.isAfter(DateTime.now()) && status == 'booked';

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status and date
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(statusIcon, size: 16, color: statusColor),
                        SizedBox(width: 6),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacer(),
                  Text(
                    '#${(index + 1).toString().padLeft(3, '0')}',
                    style: TextStyle(
                      color: subtleGray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Doctor Info
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: secondaryColor.withOpacity(0.1),
                    ),
                    child: Icon(
                      Icons.medical_services,
                      color: secondaryColor,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. $doctorName',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          department,
                          style: TextStyle(
                            color: subtleGray,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Date and Time
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 16, color: subtleGray),
                            SizedBox(width: 8),
                            Text(
                              'Date',
                              style: TextStyle(
                                color: subtleGray,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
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
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 16, color: subtleGray),
                            SizedBox(width: 8),
                            Text(
                              'Time',
                              style: TextStyle(
                                color: subtleGray,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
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

              SizedBox(height: 16),

              // Action Buttons
              if (isUpcoming)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _showAppointmentDetails(appointment);
                        },
                        icon: Icon(Icons.info_outline, size: 18),
                        label: Text('View Details'),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: secondaryColor),
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showCancelDialog(appointment, appointmentId);
                        },
                        icon: Icon(Icons.close, size: 18),
                        label: Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFF44336).withOpacity(0.1),
                          foregroundColor: Color(0xFFF44336),
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Container(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showAppointmentDetails(appointment);
                    },
                    icon: Icon(Icons.info_outline, size: 18),
                    label: Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: subtleGray.withOpacity(0.3)),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppointmentDetails(Map<String, dynamic> appointment) {
    final date = DateTime.parse(appointment['date']);
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(date);
    final time = appointment['time'];
    final status = appointment['status'];
    final doctorName = appointment['doctorName'];
    final department = appointment['department'];
    final appointmentId = appointment['appointmentId'];
    final createdAt = appointment['createdAt'];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.medical_services, color: secondaryColor, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Appointment Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: subtleGray),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Doctor Info Card
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: secondaryColor,
                      ),
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dr. $doctorName',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            department,
                            style: TextStyle(
                              color: subtleGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Details List
              _buildDetailItem('Appointment ID', appointmentId.substring(0, 8) + '...', Icons.confirmation_number),
              _buildDetailItem('Date', formattedDate, Icons.calendar_today),
              _buildDetailItem('Time', time, Icons.access_time),
              _buildDetailItem('Status', status, Icons.info),
              _buildDetailItem('Booked On', DateFormat('MMM d, yyyy').format(DateTime.parse(createdAt)), Icons.schedule),

              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('CLOSE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: subtleGray),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: subtleGray,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 4),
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

  void _showCancelDialog(Map<String, dynamic> appointment, String appointmentId) {
    final doctorName = appointment['doctorName'];
    final date = DateTime.parse(appointment['date']);
    final formattedDate = DateFormat('MMM d, yyyy').format(date);
    final time = appointment['time'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.warning, color: Color(0xFFF44336), size: 28),
            SizedBox(width: 12),
            Text(
              'Cancel Appointment',
              style: TextStyle(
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
              'Are you sure you want to cancel this appointment?',
              style: TextStyle(
                fontSize: 16,
                color: textColor,
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFF44336).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFF44336).withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appointment Details:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF44336),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('Doctor: Dr. $doctorName'),
                  Text('Date: $formattedDate'),
                  Text('Time: $time'),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              '⚠️ This action cannot be undone.',
              style: TextStyle(
                color: Color(0xFFF44336),
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'KEEP APPOINTMENT',
              style: TextStyle(
                color: subtleGray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close the dialog
              await _cancelAppointment(appointmentId, appointment);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFF44336),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('YES, CANCEL'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelAppointment(String appointmentId, Map<String, dynamic> appointment) async {
    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 12),
              Text('Cancelling appointment...'),
            ],
          ),
          backgroundColor: Color(0xFFF44336),
          duration: Duration(seconds: 5),
        ),
      );

      // Call the cancel appointment API
      final result = await FirebaseService.cancelAppointment(
        appointmentId: appointmentId,
        patientId: _patientId,
      );

      // Remove the loading snackbar
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (result['success'] == true) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Appointment cancelled successfully!'),
              ],
            ),
            backgroundColor: Color(0xFF4CAF50),
            duration: Duration(seconds: 3),
          ),
        );

        // Update the local appointment status
        final index = _allAppointments.indexWhere((a) => a['id'] == appointmentId);
        if (index != -1) {
          setState(() {
            _allAppointments[index]['status'] = 'cancelled';

            // Recalculate upcoming appointments count
            final now = DateTime.now();
            _upcomingAppointments = _allAppointments.where((appointment) {
              final appointmentDate = DateTime.parse(appointment['date']);
              return appointmentDate.isAfter(now) && appointment['status'] == 'booked';
            }).length;
          });
        }

        // Close the appointments modal if open
        Navigator.pop(context); // Close any open dialogs/modals

      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(result['message'] ?? 'Failed to cancel appointment'),
              ],
            ),
            backgroundColor: Color(0xFFF44336),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error cancelling appointment: $e');
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred. Please try again.'),
          backgroundColor: Color(0xFFF44336),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildWelcomeHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back,',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _patientName,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 16),
          Divider(color: Colors.white.withOpacity(0.3)),
          SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.white, size: 20),
              SizedBox(width: 12),
              Text(
                DateFormat('EEEE, MMMM dd, yyyy').format(DateTime.now()),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatItem(
                _upcomingAppointments.toString(),
                'Upcoming Appointments',
                Icons.upcoming,
                primaryColor,
              ),
            ],
          ),
          SizedBox(height: 24),
          Container(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookAppointmentScreen(),
                  ),
                ).then((_) => _loadPatientDashboard());
              },
              icon: Icon(Icons.add_circle_outline, size: 22),
              label: Text(
                'BOOK NEW APPOINTMENT',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.1),
            border: Border.all(color: color.withOpacity(0.2), width: 2),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        SizedBox(height: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: subtleGray,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildActionButton(
                'My Appointments',
                Icons.calendar_today,
                secondaryColor,
                _showAppointmentsModal,
              ),
              _buildActionButton(
                'Medical History',
                Icons.history,
                primaryColor,
                    () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Medical history feature coming soon'),
                      backgroundColor: primaryColor,
                    ),
                  );
                },
              ),
              _buildActionButton(
                'Health Tips',
                Icons.health_and_safety,
                Color(0xFF6AB1AB),
                    () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Health tips feature coming soon'),
                      backgroundColor: Color(0xFF6AB1AB),
                    ),
                  );
                },
              ),
              _buildActionButton(
                'Contact Clinic',
                Icons.location_on,
                Color(0xFFED7D6D),
                _launchWhatsApp,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.2), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        )
    );
  }

  Widget _buildHealthAssistant() {
    return Container(
      margin: EdgeInsets.only(top: 20, bottom: 30),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor.withOpacity(0.1), secondaryColor.withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: secondaryColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: secondaryColor,
                ),
                child: Icon(Icons.medical_information, color: Colors.white, size: 24),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Health Assistant',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Powered by Gemini AI',
                      style: TextStyle(
                        color: subtleGray,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            'Coming Soon: Get instant answers to your health questions with our AI assistant.',
            style: TextStyle(
              color: subtleGray,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          SizedBox(height: 20),
          Container(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('AI Health Assistant coming soon'),
                    backgroundColor: secondaryColor,
                  ),
                );
              },
              icon: Icon(Icons.arrow_forward, size: 18),
              label: Text(
                'LEARN MORE',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: secondaryColor, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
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
        centerTitle: true,
        title: Text(
          'Slotly',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: primaryColor, size: 26),
            onPressed: () async {
              await FirebaseService.logoutPatient();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(color: secondaryColor),
      )
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildWelcomeHeader(),
            _buildStatsCard(),
            _buildQuickActions(),
            _buildHealthAssistant(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _launchWhatsApp,
        backgroundColor: Color(0xFF25D366), // WhatsApp green
        child: Icon(Icons.chat, color: Colors.white, size: 28),
        shape: CircleBorder(),
        tooltip: 'Chat with Support',
      ),
    );
  }
}