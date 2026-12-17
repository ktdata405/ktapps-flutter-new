import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MilkService {
  static const String milkSheetUrl =
      'https://script.google.com/macros/s/AKfycby1t3jdNCejJmnucH8syd9y_CEX8rIKRoONslaJdxxQ56lwApdnPryKDUizryDJb6ZLqg/exec';

  // Cache for monthly data to avoid multiple hits for same month
  // Key: sheetName (e.g., "Jan 2024")
  final Map<String, Map<String, dynamic>> _monthlyCache = {};

  Future<Map<String, dynamic>> fetchDataForDate(String formattedDate, String sheetName) async {
    // If we have the month cached, use it
    if (_monthlyCache.containsKey(sheetName)) {
      final data = _monthlyCache[sheetName]!;
      final allRows = (data['data'] as List? ?? []);
      final forDate = allRows.where((e) => (e['date'] ?? '') == formattedDate).toList();
      final dates = allRows.map((e) => (e['date'] ?? '').toString()).toSet().toList();
      
      return {
        'rows': forDate,
        'dates': dates,
      };
    }

    try {
      final url = '$milkSheetUrl?sheetName=${Uri.encodeComponent(sheetName)}&action=list&t=${DateTime.now().millisecondsSinceEpoch}';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 12));
      if (response.statusCode < 400) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          _monthlyCache[sheetName] = data;
          final allRows = (data['data'] as List? ?? []);
          final forDate = allRows.where((e) => (e['date'] ?? '') == formattedDate).toList();
          final dates = allRows.map((e) => (e['date'] ?? '').toString()).toSet().toList();
          return {
            'rows': forDate,
            'dates': dates,
          };
        }
      }
    } catch (e) {
      debugPrint('Error fetching milk data: $e');
    }

    return {
      'rows': [],
      'dates': [],
    };
  }

  Future<List<String>> fetchDatesForCalendar(String sheetName) async {
    // If we have monthly cache, we don't need a separate network hit
    if (_monthlyCache.containsKey(sheetName)) {
      final allRows = (_monthlyCache[sheetName]!['data'] as List? ?? []);
      return allRows.map((e) => (e['date'] ?? '').toString()).toSet().toList();
    }

    try {
      final url = '$milkSheetUrl?sheetName=${Uri.encodeComponent(sheetName)}&datesOnly=true&t=${DateTime.now().millisecondsSinceEpoch}';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 12));
      if (response.statusCode < 400) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          return (data['dates'] as List? ?? []).cast<String>();
        }
      }
    } catch (e) {
      debugPrint('Error fetching calendar dates: $e');
    }
    return [];
  }

  Future<void> saveData(Map<String, dynamic> payload) async {
    final sheetName = payload['sheetName'] as String?;
    try {
      final response = await http.post(
        Uri.parse(milkSheetUrl),
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode >= 400) {
        throw Exception('Failed to save milk data: ${response.statusCode}');
      }

      // Clear cache for the month so it refreshes on next fetch
      if (sheetName != null) {
        _monthlyCache.remove(sheetName);
      }
    } catch (e) {
      debugPrint('Error saving milk data: $e');
      rethrow;
    }
  }

  Future<void> saveBulkData(List<Map<String, dynamic>> records) async {
    final payload = {
      'type': 'milk',
      'action': 'bulkAdd',
      'records': records,
    };
    try {
      final response = await http.post(
        Uri.parse(milkSheetUrl),
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode >= 400) {
        throw Exception('Failed to save bulk milk data: ${response.statusCode}');
      }

      final sheetNames = records.map((r) => _sheetNameFromDateStr(r['date'] as String)).toSet();
      for (final sheetName in sheetNames) {
        _monthlyCache.remove(sheetName);
      }
    } catch (e) {
      debugPrint('Error saving bulk milk data: $e');
      rethrow;
    }
  }

  String _sheetNameFromDateStr(String dStr) {
    final parts = dStr.split('/');
    if (parts.length == 3) {
      return '${parts[1]} ${parts[2]}';
    }
    return '';
  }

  Future<Map<String, dynamic>> fetchReport({String? month, int? year, bool fetchAll = false}) async {
    String url;
    if (fetchAll) {
      url = '$milkSheetUrl?fetchAll=true&t=${DateTime.now().millisecondsSinceEpoch}';
    } else {
      url = '$milkSheetUrl?sheetName=${Uri.encodeComponent('$month $year')}&t=${DateTime.now().millisecondsSinceEpoch}';
    }

    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (response.statusCode < 400) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Error fetching report: $e');
    }
    return {'success': false, 'data': []};
  }

  Future<void> markMonthPaid(String sheetName) async {
    final payload = {
      'type': 'milk',
      'action': 'markMonthPaid',
      'sheetName': sheetName,
      'status': 'Paid',
    };
    try {
      final response = await http.post(
        Uri.parse(milkSheetUrl),
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode >= 400) {
        throw Exception('Failed to mark month paid: ${response.statusCode}');
      }

      _monthlyCache.remove(sheetName);
    } catch (e) {
      debugPrint('Error marking month paid: $e');
      rethrow;
    }
  }
}
