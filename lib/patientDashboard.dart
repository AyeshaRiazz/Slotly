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
  Map<String, dynamic>? _nextAppointment;
  bool _hasNotification = false;
  String _notificationTitle = "";
  String _notificationMessage = "";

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

      // Get upcoming appointments count
      _upcomingAppointments = await FirebaseService.getUpcomingAppointmentsCount(_patientId);

      print('📊 Upcoming appointments: $_upcomingAppointments');

      // Get next upcoming appointment for notification
      _nextAppointment = await FirebaseService.getUpcomingAppointment(_patientId);

      // Set notification
      if (_nextAppointment != null) {
        _hasNotification = true;
        final date = DateTime.parse(_nextAppointment!['date']);
        final formattedDate = DateFormat('MMM dd, yyyy').format(date);
        _notificationTitle = "Upcoming Appointment";
        _notificationMessage = "You have an appointment with Dr. ${_nextAppointment!['doctorName']} on $formattedDate at ${_nextAppointment!['time']}";
      }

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

  void _showNotification() {
    if (_nextAppointment == null) return;

    final date = DateTime.parse(_nextAppointment!['date']);
    final formattedDate = DateFormat('EEEE, MMMM dd, yyyy').format(date);
    final formattedTime = _nextAppointment!['time'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.notifications_active, color: secondaryColor, size: 24),
            SizedBox(width: 12),
            Text(
              'Next Appointment',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: textColor,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: secondaryColor.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.medical_services, color: secondaryColor, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Dr. ${_nextAppointment!['doctorName']}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.work, color: subtleGray, size: 16),
                      SizedBox(width: 10),
                      Text(
                        _nextAppointment!['department'],
                        style: TextStyle(color: subtleGray),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            _buildAppointmentDetail('Date', formattedDate, Icons.calendar_today),
            SizedBox(height: 12),
            _buildAppointmentDetail('Time', formattedTime, Icons.access_time),
            SizedBox(height: 12),
            _buildAppointmentDetail('Status', 'Confirmed', Icons.check_circle),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'CLOSE',
              style: TextStyle(color: subtleGray),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to appointments screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: secondaryColor,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('VIEW DETAILS'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentDetail(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: secondaryColor.withOpacity(0.1),
          ),
          child: Icon(icon, size: 18, color: secondaryColor),
        ),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: subtleGray,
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
      ],
    );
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
                    () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('My Appointments screen coming soon'),
                      backgroundColor: secondaryColor,
                    ),
                  );
                },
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
                    () {
                  _launchWhatsApp();
                },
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
      ),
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
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  _hasNotification ? Icons.notifications_active : Icons.notifications_outlined,
                  color: _hasNotification ? primaryColor : textColor,
                  size: 26,
                ),
                onPressed: _hasNotification ? _showNotification : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('No upcoming appointments'),
                      backgroundColor: secondaryColor,
                    ),
                  );
                },
              ),
              if (_hasNotification)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.logout, color: primaryColor, size: 26),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('patient_email');
              await prefs.remove('patient_password');
              await prefs.remove('patient_id');
              await prefs.remove('patient_id_token');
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