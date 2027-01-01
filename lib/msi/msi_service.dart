import 'dart:convert';
import 'package:http/http.dart' as http;

class MsiService {
  static const String msiEndpoint =
      'https://script.google.com/macros/s/AKfycby2x42PpMteOHkUzlIkVgGnh2Few7lyTvCD3zD3ofgWFcDtoHZrq2wPA8SBsrLJec8G/exec';
  Future<dynamic> fetchReport() async {
    final response = await http.get(Uri.parse('$msiEndpoint?action=getReport&t=${DateTime.now().millisecondsSinceEpoch}'));
    if (response.statusCode < 400) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to fetch MSI report');
  }

  Future<Map<String, dynamic>> fetchData(String month, String year, String user) async {
    final url = '$msiEndpoint?action=getData&month=$month&year=$year&user=$user&t=${DateTime.now().millisecondsSinceEpoch}';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode < 400) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to fetch MSI data');
  }

  Future<void> saveData(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse(msiEndpoint),
      headers: {'Content-Type': 'text/plain;charset=utf-8'},
      body: jsonEncode(payload),
    );
    if (response.statusCode >= 400) {
      throw Exception('Failed to save MSI data');
    }
    final data = jsonDecode(response.body);
    if (data['success'] != true) {
      throw Exception(data['error'] ?? 'Failed to save MSI data');
    }
  }

  Future<dynamic> fetchXirr() async {
    final response = await http.get(Uri.parse('$msiEndpoint?action=getXirr&t=${DateTime.now().millisecondsSinceEpoch}'));
    if (response.statusCode < 400) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to fetch XIRR data');
  }

  Future<void> saveXirr(List<Map<String, dynamic>> items) async {
    final response = await http.post(
      Uri.parse(msiEndpoint),
      headers: {'Content-Type': 'text/plain;charset=utf-8'},
      body: jsonEncode({'action': 'saveXirr', 'items': items}),
    );
    if (response.statusCode >= 400) {
      throw Exception('Failed to save XIRR data');
    }
  }
}
