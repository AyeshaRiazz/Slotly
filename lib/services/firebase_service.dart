import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:slotly_app/models/doctor.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class FirebaseService {
  // Copy API key from firebase_options.dart
  static String apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
  static const String projectId = 'slotly-aa835';

  // REST API URLs
  static String get authUrl => 'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey';
  static String get loginUrl => 'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey';
  static String get firestoreUrl => 'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents';

  // Store the ID token for authenticated requests (For ADMIN only)
  static String? _adminIdToken;

  // Initialize token from storage (Admin only)
  static Future<void> _initializeAdminToken() async {
    if (_adminIdToken == null) {
      final prefs = await SharedPreferences.getInstance();
      _adminIdToken = prefs.getString('admin_token');
    }
  }

  // Get ID token from email/password (Admin only)
  static Future<void> _refreshAdminToken() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('admin_email');
    final password = prefs.getString('admin_password');

    if (email == null || password == null) return;

    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _adminIdToken = data['idToken'];
        await prefs.setString('admin_token', _adminIdToken!);
      }
    } catch (e) {
      print('Admin token refresh failed: $e');
    }
  }

  // Get headers with authentication (For ADMIN operations only)
  static Future<Map<String, String>> _getAdminHeaders() async {
    await _initializeAdminToken();

    if (_adminIdToken == null) {
      await _refreshAdminToken();
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_adminIdToken',
    };
  }

  // ============ ADMIN METHODS ============

  // Sign up method (Admin)
  static Future<Map<String, dynamic>> signUpAdmin({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      print('🔄 [ADMIN] Signing up: $email');

      final response = await http.post(
        Uri.parse(authUrl),
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userId = data['localId'];
        _adminIdToken = data['idToken'];

        // Save admin credentials and token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_email', email);
        await prefs.setString('admin_password', password);
        await prefs.setString('admin_id', userId);
        await prefs.setString('admin_token', _adminIdToken!);

        return {'success': true, 'userId': userId, 'email': email};
      } else {
        final error = json.decode(response.body)['error']['message'];
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login method (Admin)
  static Future<Map<String, dynamic>> loginAdmin({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userId = data['localId'];
        _adminIdToken = data['idToken'];

        // Save admin credentials and token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_email', email);
        await prefs.setString('admin_password', password);
        await prefs.setString('admin_id', userId);
        await prefs.setString('admin_token', _adminIdToken!);

        return {'success': true, 'userId': userId, 'email': email};
      } else {
        final error = json.decode(response.body)['error']['message'];
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Add doctor to Firestore (Admin only)
  static Future<Map<String, dynamic>> registerDoctor(Map<String, dynamic> doctorData) async {
    try {
      print('🚀 [ADMIN] Saving doctor to Firestore...');

      // Get admin ID from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final adminId = prefs.getString('admin_id');

      // Add metadata
      final timestamp = DateTime.now().toIso8601String();
      final doctorId = 'doctor_${DateTime.now().millisecondsSinceEpoch}';

      final firestoreData = {
        'fields': {
          'name': {'stringValue': doctorData['name']},
          'department': {'stringValue': doctorData['department']},
          'specialist': {'stringValue': doctorData['specialist']},
          'education': {'stringValue': doctorData['education']},
          'phone': {'stringValue': doctorData['phone']},
          'fees': {'integerValue': doctorData['fees'].toString()},
          'timeSlots': {
            'arrayValue': {
              'values': (doctorData['timeSlots'] as List<String>).map((slot) => {
                'stringValue': slot
              }).toList()
            }
          },
          'registeredBy': {'stringValue': adminId ?? 'unknown'},
          'doctorId': {'stringValue': doctorId},
          'status': {'stringValue': doctorData['status']},
          'createdAt': {'stringValue': timestamp},
          'updatedAt': {'stringValue': timestamp},
        }
      };

      // Generate document ID from phone number
      final phone = doctorData['phone'].replaceAll(RegExp(r'[^0-9]'), '');
      final docId = 'doctor_$phone';

      // Make Firestore REST API call with admin auth
      final response = await http.post(
        Uri.parse('$firestoreUrl/doctors?documentId=$docId'),
        headers: await _getAdminHeaders(),
        body: json.encode(firestoreData),
      );

      print('📡 [ADMIN] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ [ADMIN] Doctor saved successfully to Firestore!');

        // Parse the response to get the document ID
        final responseData = json.decode(response.body);
        final savedDocId = responseData['name'].split('/').last;

        return {
          'success': true,
          'doctorId': savedDocId,
          'documentId': savedDocId,
          'message': 'Doctor registered successfully',
        };
      } else {
        print('❌ [ADMIN] Firestore Error: ${response.body}');
        throw Exception('Failed to save doctor: ${response.body}');
      }

    } catch (e) {
      print('❌ [ADMIN] Error saving doctor: $e');
      rethrow;
    }
  }

  // Get all doctors from Firestore (Admin - uses admin auth)
  static Future<List<Map<String, dynamic>>> getDoctors() async {
    try {
      final response = await http.get(
        Uri.parse('$firestoreUrl/doctors'),
        headers: await _getAdminHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] as List? ?? [];

        return documents.map((doc) {
          final fields = doc['fields'];
          return {
            'id': doc['name'].split('/').last,
            'name': fields['name']['stringValue'] ?? '',
            'department': fields['department']['stringValue'] ?? '',
            'specialist': fields['specialist']['stringValue'] ?? '',
            'phone': fields['phone']['stringValue'] ?? '',
            'fees': int.tryParse(fields['fees']['integerValue'] ?? '0') ?? 0,
            'status': fields['status']['stringValue'] ?? 'active',
          };
        }).toList();
      } else {
        throw Exception('Failed to fetch doctors');
      }
    } catch (e) {
      print('[ADMIN] Error getting doctors: $e');
      return [];
    }
  }

  // Get all doctors with Doctor objects (Admin)
  static Future<List<Doctor>> getAllDoctors() async {
    try {
      print('🔄 [ADMIN] Fetching all doctors...');

      final headers = await _getAdminHeaders();
      final response = await http.get(
        Uri.parse('$firestoreUrl/doctors'),
        headers: headers,
      );

      print('📡 [ADMIN] Fetch doctors response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] as List? ?? [];

        final doctors = documents.map((doc) {
          final docId = doc['name'].split('/').last;
          return Doctor.fromFirestore(doc, docId);
        }).toList();

        print('✅ [ADMIN] Fetched ${doctors.length} doctors');
        return doctors;
      } else {
        print('❌ [ADMIN] Failed to fetch doctors: ${response.body}');
        throw Exception('Failed to fetch doctors: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [ADMIN] Error fetching doctors: $e');
      rethrow;
    }
  }

  // Delete doctor from Firestore (Admin)
  static Future<Map<String, dynamic>> deleteDoctor(String doctorId) async {
    try {
      print('🗑️ [ADMIN] Deleting doctor from Firestore: $doctorId');

      final headers = await _getAdminHeaders();
      final response = await http.delete(
        Uri.parse('$firestoreUrl/doctors/$doctorId'),
        headers: headers,
      );

      print('📡 [ADMIN] Delete doctor response: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ [ADMIN] Doctor deleted successfully from Firestore!');
        return {
          'success': true,
          'message': 'Doctor deleted successfully',
        };
      } else {
        print('❌ [ADMIN] Failed to delete doctor: ${response.body}');
        throw Exception('Failed to delete doctor: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [ADMIN] Error deleting doctor: $e');
      rethrow;
    }
  }

  // Update doctor in Firestore (Admin)
  static Future<Map<String, dynamic>> updateDoctor(
      String doctorId,
      Map<String, dynamic> doctorData
      ) async {
    try {
      print('🔄 [ADMIN] Updating doctor in Firestore: $doctorId');

      // Add updated timestamp
      doctorData['updatedAt'] = DateTime.now().toIso8601String();

      // Prepare Firestore format
      final fields = <String, dynamic>{};

      // Convert data to Firestore format
      doctorData.forEach((key, value) {
        if (value is String) {
          fields[key] = {'stringValue': value};
        } else if (value is int) {
          fields[key] = {'integerValue': value.toString()};
        } else if (value is List<String>) {
          fields[key] = {
            'arrayValue': {
              'values': value.map((item) => {'stringValue': item}).toList()
            }
          };
        } else if (value is bool) {
          fields[key] = {'booleanValue': value};
        } else if (value is double) {
          fields[key] = {'doubleValue': value};
        }
      });

      final firestoreData = {
        'fields': fields,
      };

      final headers = await _getAdminHeaders();
      final response = await http.patch(
        Uri.parse('$firestoreUrl/doctors/$doctorId'),
        headers: headers,
        body: json.encode(firestoreData),
      );

      print('📡 [ADMIN] Update doctor response: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ [ADMIN] Doctor updated successfully in Firestore!');
        return {
          'success': true,
          'message': 'Doctor updated successfully',
        };
      } else {
        print('❌ [ADMIN] Failed to update doctor: ${response.body}');
        throw Exception('Failed to update doctor: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [ADMIN] Error updating doctor: $e');
      rethrow;
    }
  }

  // Logout (Admin)
  static Future<void> logoutAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_email');
    await prefs.remove('admin_password');
    await prefs.remove('admin_id');
    await prefs.remove('admin_token');
    _adminIdToken = null;
  }

  static Future<bool> isAdminLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('admin_email') != null &&
        prefs.getString('admin_password') != null;
  }

  // ============ PATIENT METHODS (Use API key directly) ============

  // Get patient by ID - FIXED: Use API key for public access
  static Future<Map<String, dynamic>> getPatientById(String patientId) async {
    try {
      print('🔄 [PATIENT] Getting patient data for: $patientId');

      // Use API key for public access
      final url = '$firestoreUrl/patients/$patientId?key=$apiKey';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 [PATIENT] Patient response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final fields = data['fields'];
        return {
          'id': data['name'].split('/').last,
          'fullName': fields['fullName']?['stringValue'] ?? '',
          'email': fields['email']?['stringValue'] ?? '',
          'phone': fields['phone']?['stringValue'] ?? '',
          'dateOfBirth': fields['dateOfBirth']?['stringValue'] ?? '',
        };
      } else {
        print('❌ [PATIENT] Failed to fetch patient: ${response.statusCode}');
        // Return empty patient data instead of throwing
        return {
          'id': patientId,
          'fullName': '',
          'email': '',
          'phone': '',
          'dateOfBirth': '',
        };
      }
    } catch (e) {
      print('❌ [PATIENT] Error fetching patient: $e');
      return {
        'id': patientId,
        'fullName': '',
        'email': '',
        'phone': '',
        'dateOfBirth': '',
      };
    }
  }

  // Get patient appointments - FIXED: Use API key for public access
  static Future<List<Map<String, dynamic>>> getPatientAppointments(String patientId) async {
    try {
      print('🔄 [PATIENT] Getting appointments for patient: $patientId');

      // Use API key for public access
      final url = '$firestoreUrl/appointments?key=$apiKey';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 [PATIENT] Appointments response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] as List? ?? [];

        print('📊 [PATIENT] Found ${documents.length} total appointments');

        // Filter manually by patientId
        final filteredAppointments = documents.where((doc) {
          try {
            final fields = doc['fields'];
            final docPatientId = fields['patientId']?['stringValue'] ?? '';
            return docPatientId == patientId;
          } catch (e) {
            return false;
          }
        }).map((doc) {
          final fields = doc['fields'];
          return {
            'id': doc['name'].split('/').last,
            'appointmentId': fields['appointmentId']?['stringValue'] ?? '',
            'doctorId': fields['doctorId']?['stringValue'] ?? '',
            'doctorName': fields['doctorName']?['stringValue'] ?? '',
            'department': fields['department']?['stringValue'] ?? '',
            'date': fields['date']?['stringValue'] ?? '',
            'time': fields['time']?['stringValue'] ?? '',
            'status': fields['status']?['stringValue'] ?? 'pending',
            'createdAt': fields['createdAt']?['stringValue'] ?? '',
          };
        }).toList();

        print('✅ [PATIENT] Found ${filteredAppointments.length} appointments for patient');
        return filteredAppointments;
      } else {
        print('❌ [PATIENT] Failed to fetch appointments: ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ [PATIENT] Error fetching appointments: $e');
      return [];
    }
  }

  // Check if slot is already booked - FIXED: Use API key
  static Future<bool> isSlotBooked(String doctorId, String date, String time) async {
    try {
      print('🔍 [PATIENT] Checking if slot is booked: $doctorId, $date, $time');

      // Use API key for public access
      final url = '$firestoreUrl/appointments?key=$apiKey';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] as List? ?? [];

        // Filter manually
        final conflictingAppointments = documents.where((doc) {
          try {
            final fields = doc['fields'];
            final docDoctorId = fields['doctorId']?['stringValue'] ?? '';
            final docDate = fields['date']?['stringValue'] ?? '';
            final docTime = fields['time']?['stringValue'] ?? '';
            final docStatus = fields['status']?['stringValue'] ?? '';

            return docDoctorId == doctorId &&
                docDate == date &&
                docTime == time &&
                docStatus == 'booked';
          } catch (e) {
            return false;
          }
        });

        final isBooked = conflictingAppointments.isNotEmpty;
        print('📊 [PATIENT] Slot booked status: $isBooked');
        return isBooked;
      }
      return false;
    } catch (e) {
      print('❌ [PATIENT] Error checking slot availability: $e');
      return true; // Assume booked if error
    }
  }

  // Book appointment - FIXED: Use API key for write access
  static Future<Map<String, dynamic>> bookAppointment({
    required String patientId,
    required String patientName,
    required String doctorId,
    required String doctorName,
    required String department,
    required String date,
    required String time,
  }) async {
    try {
      print('🔄 [PATIENT] Starting appointment booking...');

      // Check if slot is already booked
      final isBooked = await isSlotBooked(doctorId, date, time);
      if (isBooked) {
        return {
          'success': false,
          'message': 'This time slot is already booked. Please choose another time.',
        };
      }

      // Use API key for write access
      final appointmentId = 'appointment_${DateTime.now().millisecondsSinceEpoch}';
      final timestamp = DateTime.now().toIso8601String();

      final appointmentData = {
        'fields': {
          'appointmentId': {'stringValue': appointmentId},
          'patientId': {'stringValue': patientId},
          'patientName': {'stringValue': patientName},
          'doctorId': {'stringValue': doctorId},
          'doctorName': {'stringValue': doctorName},
          'department': {'stringValue': department},
          'date': {'stringValue': date},
          'time': {'stringValue': time},
          'status': {'stringValue': 'booked'},
          'createdAt': {'stringValue': timestamp},
          'updatedAt': {'stringValue': timestamp},
        }
      };

      // Use API key in URL for write access
      final url = '$firestoreUrl/appointments?documentId=$appointmentId&key=$apiKey';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(appointmentData),
      );

      print('📡 [PATIENT] Book appointment response: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ [PATIENT] Appointment booked successfully!');
        return {
          'success': true,
          'message': 'Appointment booked successfully',
          'appointmentId': appointmentId,
        };
      } else {
        print('❌ [PATIENT] Failed to book appointment: ${response.body}');
        return {
          'success': false,
          'message': 'Failed to book appointment. Please try again.',
        };
      }
    } catch (e) {
      print('❌ [PATIENT] Error booking appointment: $e');
      return {
        'success': false,
        'message': 'An error occurred. Please try again.',
      };
    }
  }

  // Get upcoming appointment for notifications
  static Future<Map<String, dynamic>?> getUpcomingAppointment(String patientId) async {
    try {
      final appointments = await getPatientAppointments(patientId);
      final now = DateTime.now();

      // Sort appointments by date (ascending)
      appointments.sort((a, b) {
        final dateA = DateTime.parse(a['date']);
        final dateB = DateTime.parse(b['date']);
        return dateA.compareTo(dateB);
      });

      // Find the next upcoming appointment
      for (var appointment in appointments) {
        final appointmentDate = DateTime.parse(appointment['date']);
        if (appointmentDate.isAfter(now) && appointment['status'] == 'booked') {
          return appointment;
        }
      }
      return null;
    } catch (e) {
      print('❌ [PATIENT] Error getting upcoming appointment: $e');
      return null;
    }
  }

  // Get upcoming appointments count
  static Future<int> getUpcomingAppointmentsCount(String patientId) async {
    try {
      final appointments = await getPatientAppointments(patientId);
      final now = DateTime.now();

      final upcomingCount = appointments.where((appointment) {
        final appointmentDate = DateTime.parse(appointment['date']);
        return appointmentDate.isAfter(now) && appointment['status'] == 'booked';
      }).length;

      print('📊 [PATIENT] Upcoming appointments count: $upcomingCount');
      return upcomingCount;
    } catch (e) {
      print('❌ [PATIENT] Error counting upcoming appointments: $e');
      return 0;
    }
  }

  // Get doctors with available slots (For patients - public access)
  static Future<List<Doctor>> getAvailableDoctors() async {
    try {
      print('🔄 [PATIENT] Getting available doctors for patients...');

      // Use PUBLIC access for patients
      final doctors = await getDoctorsForPatients();

      print('📊 [PATIENT] Total doctors from public API: ${doctors.length}');

      // Filter only active doctors with time slots
      final availableDoctors = doctors.where((doctor) {
        final isAvailable = (doctor.status == 'active' || doctor.status == 'available');
        final hasTimeSlots = doctor.timeSlots.isNotEmpty;

        return isAvailable && hasTimeSlots;
      }).toList();

      print('✅ [PATIENT] Available doctors for patients: ${availableDoctors.length}');
      return availableDoctors;

    } catch (e) {
      print('❌ [PATIENT] Error getting available doctors: $e');
      return [];
    }
  }

  // Get doctors for patients (Public access with API key)
  static Future<List<Doctor>> getDoctorsForPatients() async {
    try {
      print('🔄 [PATIENT] Fetching doctors for patients (public access)...');

      // Use API key for public read access
      final url = 'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/doctors?key=$apiKey';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 [PATIENT] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] as List? ?? [];

        final doctors = documents.map((doc) {
          final docId = doc['name'].split('/').last;
          return Doctor.fromFirestore(doc, docId);
        }).toList();

        print('✅ [PATIENT] Successfully fetched ${doctors.length} doctors');
        return doctors;
      } else {
        print('❌ [PATIENT] Failed with status ${response.statusCode}: ${response.body}');
        throw Exception('Failed to fetch doctors: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [PATIENT] Error fetching doctors: $e');
      rethrow;
    }
  }

  // ============ PATIENT AUTH METHODS ============

  // Patient sign up (separate from admin)
  static Future<Map<String, dynamic>> signUpPatient({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      print('🔄 [PATIENT] Patient signing up: $email');

      final response = await http.post(
        Uri.parse(authUrl),
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userId = data['localId'];

        // Save patient credentials (NO token needed for API key access)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('patient_email', email);
        await prefs.setString('patient_password', password);
        await prefs.setString('patient_id', userId);
        await prefs.setString('patient_name', fullName);

        return {'success': true, 'userId': userId, 'email': email};
      } else {
        final error = json.decode(response.body)['error']['message'];
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Patient login
  static Future<Map<String, dynamic>> loginPatient({
    required String email,
    required String password,
  }) async {
    try {
      print('🔄 [PATIENT] Patient logging in: $email');

      final response = await http.post(
        Uri.parse(loginUrl),
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userId = data['localId'];

        // Save patient credentials
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('patient_email', email);
        await prefs.setString('patient_password', password);
        await prefs.setString('patient_id', userId);

        // Try to get patient name
        try {
          final patientData = await getPatientById(userId);
          if (patientData['fullName'] != null && patientData['fullName'].isNotEmpty) {
            await prefs.setString('patient_name', patientData['fullName']);
          }
        } catch (e) {
          print('⚠️ [PATIENT] Could not fetch patient name: $e');
        }

        return {'success': true, 'userId': userId, 'email': email};
      } else {
        final error = json.decode(response.body)['error']['message'];
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Patient logout
  static Future<void> logoutPatient() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('patient_email');
    await prefs.remove('patient_password');
    await prefs.remove('patient_id');
    await prefs.remove('patient_name');
  }

  // Check if patient is logged in
  static Future<bool> isPatientLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('patient_email') != null &&
        prefs.getString('patient_password') != null;
  }

  // Cancel appointment
  static Future<Map<String, dynamic>> cancelAppointment({
    required String appointmentId,
    required String patientId,
  }) async {
    try {
      print('🔄 [PATIENT] Cancelling appointment: $appointmentId');

      // First, get the appointment to verify it belongs to the patient
      final url = '$firestoreUrl/appointments/$appointmentId?key=$apiKey';

      final getResponse = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (getResponse.statusCode == 200) {
        final data = json.decode(getResponse.body);
        final fields = data['fields'];
        final appointmentPatientId = fields['patientId']?['stringValue'] ?? '';

        // Verify the appointment belongs to this patient
        if (appointmentPatientId != patientId) {
          return {
            'success': false,
            'message': 'You are not authorized to cancel this appointment.',
          };
        }

        // Prepare update data - change status to 'cancelled'
        final updateData = {
          'fields': {
            'status': {'stringValue': 'cancelled'},
            'updatedAt': {'stringValue': DateTime.now().toIso8601String()},
          }
        };

        // Use PATCH to update only the status field
        final patchUrl = '$firestoreUrl/appointments/$appointmentId?updateMask.fieldPaths=status&updateMask.fieldPaths=updatedAt&key=$apiKey';

        final response = await http.patch(
          Uri.parse(patchUrl),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(updateData),
        );

        print('📡 [PATIENT] Cancel appointment response: ${response.statusCode}');

        if (response.statusCode == 200) {
          print('✅ [PATIENT] Appointment cancelled successfully!');
          return {
            'success': true,
            'message': 'Appointment cancelled successfully',
          };
        } else {
          print('❌ [PATIENT] Failed to cancel appointment: ${response.body}');
          return {
            'success': false,
            'message': 'Failed to cancel appointment. Please try again.',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Appointment not found.',
        };
      }
    } catch (e) {
      print('❌ [PATIENT] Error cancelling appointment: $e');
      return {
        'success': false,
        'message': 'An error occurred. Please try again.',
      };
    }
  }
}