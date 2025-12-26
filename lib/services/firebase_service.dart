import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:slotly_app/models/doctor.dart';

class FirebaseService {
  // Copy API key from firebase_options.dart
  static const String apiKey = 'AIzaSyAva649fSkfvuJJ9ZoyP9dyiRhAYUhkd1w';
  static const String projectId = 'slotly-aa835';

  // REST API URLs
  static String get authUrl => 'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey';
  static String get loginUrl => 'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey';
  static String get firestoreUrl => 'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents';

  // Store the ID token for authenticated requests
  static String? _idToken;

  // Initialize token from storage
  static Future<void> _initializeToken() async {
    if (_idToken == null) {
      final prefs = await SharedPreferences.getInstance();
      _idToken = prefs.getString('id_token');
    }
  }

  // Get ID token from email/password
  static Future<void> _refreshToken() async {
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
        _idToken = data['idToken'];
        await prefs.setString('id_token', _idToken!);
      }
    } catch (e) {
      print('Token refresh failed: $e');
    }
  }

  // Get headers with authentication
  static Future<Map<String, String>> _getHeaders() async {
    await _initializeToken();

    if (_idToken == null) {
      await _refreshToken();
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_idToken',
    };
  }

  // Sign up method (update to save token)
  static Future<Map<String, dynamic>> signUpAdmin({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      print('🔄 Signing up: $email');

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
        _idToken = data['idToken'];

        // Save credentials and token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_email', email);
        await prefs.setString('admin_password', password);
        await prefs.setString('admin_id', userId);
        await prefs.setString('id_token', _idToken!);

        return {'success': true, 'userId': userId, 'email': email};
      } else {
        final error = json.decode(response.body)['error']['message'];
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login method (update to save token)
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
        _idToken = data['idToken'];

        // Save credentials and token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_email', email);
        await prefs.setString('admin_password', password);
        await prefs.setString('admin_id', userId);
        await prefs.setString('id_token', _idToken!);

        return {'success': true, 'userId': userId, 'email': email};
      } else {
        final error = json.decode(response.body)['error']['message'];
        throw Exception(error);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Add doctor to Firestore
  static Future<Map<String, dynamic>> registerDoctor(Map<String, dynamic> doctorData) async {
    try {
      print('🚀 Saving doctor to Firestore...');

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

      // Generate document ID from phone number (or use auto-generated)
      final phone = doctorData['phone'].replaceAll(RegExp(r'[^0-9]'), '');
      final docId = 'doctor_$phone';

      // Make Firestore REST API call
      final response = await http.post(
        Uri.parse('$firestoreUrl/doctors?documentId=$docId'),
        headers: await _getHeaders(),
        body: json.encode(firestoreData),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Doctor saved successfully to Firestore!');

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
        print('❌ Firestore Error: ${response.body}');
        throw Exception('Failed to save doctor: ${response.body}');
      }

    } catch (e) {
      print('❌ Error saving doctor: $e');
      rethrow;
    }
  }

  // Get all doctors from Firestore
  static Future<List<Map<String, dynamic>>> getDoctors() async {
    try {
      final response = await http.get(
        Uri.parse('$firestoreUrl/doctors'),
        headers: await _getHeaders(),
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
      print('Error getting doctors: $e');
      return [];
    }
  }

  // Logout (clear token too)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_email');
    await prefs.remove('admin_password');
    await prefs.remove('admin_id');
    await prefs.remove('id_token');
    _idToken = null;
  }

  static Future<bool> isAdminLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('admin_email') != null &&
        prefs.getString('admin_password') != null;
  }

  // Add to your existing FirebaseService class

// Get all doctors from Firestore
  static Future<List<Doctor>> getAllDoctors() async {
    try {
      print('🔄 Fetching all doctors...');

      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$firestoreUrl/doctors'),
        headers: headers,
      );

      print('📡 Fetch doctors response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] as List? ?? [];

        final doctors = documents.map((doc) {
          final docId = doc['name'].split('/').last;
          return Doctor.fromFirestore(doc, docId);
        }).toList();

        print('✅ Fetched ${doctors.length} doctors');
        return doctors;
      } else {
        print('❌ Failed to fetch doctors: ${response.body}');
        throw Exception('Failed to fetch doctors: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching doctors: $e');
      rethrow;
    }
  }
  // In firebase_service.dart - Add this method to your FirebaseService class

// Delete doctor from Firestore
  static Future<Map<String, dynamic>> deleteDoctor(String doctorId) async {
    try {
      print('🗑️ Deleting doctor from Firestore: $doctorId');

      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$firestoreUrl/doctors/$doctorId'),
        headers: headers,
      );

      print('📡 Delete doctor response: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Doctor deleted successfully from Firestore!');
        return {
          'success': true,
          'message': 'Doctor deleted successfully',
        };
      } else {
        print('❌ Failed to delete doctor: ${response.body}');
        throw Exception('Failed to delete doctor: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting doctor: $e');
      rethrow;
    }
  }
  // In firebase_service.dart - Add this method to your FirebaseService class

// Update doctor in Firestore
  static Future<Map<String, dynamic>> updateDoctor(
      String doctorId,
      Map<String, dynamic> doctorData
      ) async {
    try {
      print('🔄 Updating doctor in Firestore: $doctorId');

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

      final headers = await _getHeaders();
      final response = await http.patch(
        Uri.parse('$firestoreUrl/doctors/$doctorId'),
        headers: headers,
        body: json.encode(firestoreData),
      );

      print('📡 Update doctor response: ${response.statusCode}');
      print('📡 Update response body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Doctor updated successfully in Firestore!');
        return {
          'success': true,
          'message': 'Doctor updated successfully',
        };
      } else {
        print('❌ Failed to update doctor: ${response.body}');
        throw Exception('Failed to update doctor: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating doctor: $e');
      rethrow;
    }
  }
}