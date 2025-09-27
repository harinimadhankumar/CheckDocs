import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/certificate.dart';
import '../utils/constants.dart';
import 'storage_service.dart';
import 'package:http_parser/http_parser.dart';
class ApiService {
  static String get _baseUrl => AppConstants.baseUrl;

  static Future<Map<String, String>> _getHeaders() async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, String>> _getMultipartHeaders() async {
    final token = await StorageService.getToken();
    return {
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Certificate upload with type-specific fields
  static Future<Map<String, dynamic>> uploadCertificate({
    required String studentName,
    required String studentEmail,
    required String certificateId,
    required CertificateType certificateType,
    required DateTime issueDate,
    required String filePath,
    required Uint8List fileBytes,
    required String fileName,
    required Map<String, String> typeSpecificFields,
  }) async {
    try {
      print('Starting certificate upload...');
      print('Student Name: $studentName');
      print('Student Email: $studentEmail');
      print('Certificate ID: $certificateId');
      print('Certificate Type: $certificateType');
      print('Issue Date: $issueDate');
      print('File Name: $fileName');
      print('File Size: ${fileBytes.length}');
      print('Type-specific fields: $typeSpecificFields');

      final headers = await _getMultipartHeaders();
      print('Headers: $headers');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/certificates/upload'),
      );

      request.headers.addAll(headers);
      request.fields['studentName'] = studentName;
      request.fields['studentEmail'] = studentEmail;
      request.fields['certificateId'] = certificateId;
      request.fields['certificateType'] = certificateType.toString().split('.').last.toUpperCase();
      request.fields['issueDate'] = issueDate.toIso8601String().split('T')[0];

      // Add type-specific fields
      typeSpecificFields.forEach((key, value) {
        request.fields[key] = value;
      });

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
        contentType: MediaType.parse('application/pdf'),
      ));

      print('Sending request to: ${request.url}');
      final streamedResponse = await request.send();
      print('Response status: ${streamedResponse.statusCode}');

      final response = await http.Response.fromStream(streamedResponse);
      print('Response body: ${response.body}');

      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Empty response from server'};
      }

      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        print('JSON decode error: $e');
        return {'success': false, 'message': 'Invalid response format: ${response.body}'};
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message'], 'certificateId': data['certificateId']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Upload failed'};
      }
    } catch (e) {
      print('Upload error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Get student certificates
  static Future<Map<String, dynamic>> getStudentCertificates() async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse('$_baseUrl/certificates/student'),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final certificatesJson = data['certificates'] as List;
        final certificates = certificatesJson.map((json) => Certificate.fromJson(json)).toList();
        return {'success': true, 'certificates': certificates};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to get certificates'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Download certificate
  static Future<Map<String, dynamic>> downloadCertificate(String certificateId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'No token found'};
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/certificates/download/$certificateId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.bodyBytes,
          'contentType': response.headers['content-type'] ?? 'application/pdf',
          'contentLength': response.contentLength ?? response.bodyBytes.length,
        };
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['message'] ?? 'Download failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // View certificate for verification
  static Future<Map<String, dynamic>> viewCertificateForVerification(String certificateId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'No token found'};
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/certificates/view/$certificateId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.bodyBytes,
          'contentType': response.headers['content-type'] ?? 'application/pdf',
        };
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['message'] ?? 'Failed to view certificate'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Verify certificate by Certificate ID
  static Future<CertificateVerificationResult> verifyCertificateByCertificateId(String certificateId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/certificates/verify?certificateId=${Uri.encodeComponent(certificateId)}'),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return CertificateVerificationResult.fromJson(data);
      } else {
        return CertificateVerificationResult(
          isValid: false,
          message: data['message'] ?? 'Verification failed',
        );
      }
    } catch (e) {
      return CertificateVerificationResult(
        isValid: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Search certificate manually
  static Future<Map<String, dynamic>> searchCertificate(String certificateId, {CertificateType? certificateType}) async {
    try {
      String url = '$_baseUrl/certificates/search?certificateId=${Uri.encodeComponent(certificateId)}';
      if (certificateType != null) {
        url += '&certificateType=${certificateType.toString().split('.').last.toUpperCase()}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        if (data['found'] == true) {
          final certificate = Certificate.fromJson(data['certificate'] ?? {});
          return {'success': true, 'found': true, 'certificate': certificate};
        } else {
          return {'success': true, 'found': false, 'message': data['message']};
        }
      } else {
        return {'success': false, 'message': data['message'] ?? 'Search failed'};
      }
    } catch (e) {
      print('Error in searchCertificate: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Get all certificates (Admin only)
  static Future<Map<String, dynamic>> getAllCertificates() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$_baseUrl/certificates/all'),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final certificatesJson = data['certificates'] as List;
        final certificates = certificatesJson.map((json) => Certificate.fromJson(json)).toList();
        return {'success': true, 'certificates': certificates};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to get certificates'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}