import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'wallet_models.dart';

class WalletService {
  static const String _endpoint =
      'https://script.google.com/macros/s/AKfycbylSbnrsalvp2H_g67AzqRYIPEkrHbpEDCHPrdCSNsraG5XWqx3SkFtpWcQuG-y_6RF/exec';

  Future<List<WalletRecord>> fetchEntries() async {
    try {
      final response = await http.get(Uri.parse('$_endpoint?action=listWalletEntries&t=${DateTime.now().millisecondsSinceEpoch}'));
      if (response.statusCode < 400) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> list = data['data'];
          return list.map((item) => WalletRecord.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching wallet entries: $e');
      return [];
    }
  }

  Future<bool> addEntry(Map<String, dynamic> payload) async {
    try {
      final Map<String, String> params = {
        'action': 'addWalletEntry',
        'savedAt': DateTime.now().toIso8601String(),
        't': DateTime.now().millisecondsSinceEpoch.toString(),
      };
      
      payload.forEach((key, value) {
        if (value != null) {
          params[key] = value.toString();
        }
      });
      
      final uri = Uri.parse(_endpoint).replace(queryParameters: params);
      final response = await http.get(uri); // Apps Script doGet handles it
      if (response.statusCode < 400) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Error adding wallet entry: $e');
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    try {
      final Map<String, String> params = {
        'action': 'deleteWalletEntry',
        'id': id,
        't': DateTime.now().millisecondsSinceEpoch.toString(),
      };
      
      final uri = Uri.parse(_endpoint).replace(queryParameters: params);
      final response = await http.get(uri);
      if (response.statusCode < 400) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Error deleting wallet entry: $e');
      return false;
    }
  }

  Future<bool> updateEntry(Map<String, dynamic> payload) async {
    try {
      final Map<String, String> params = {
        'action': 'updateWalletEntry',
        't': DateTime.now().millisecondsSinceEpoch.toString(),
      };
      
      payload.forEach((key, value) {
        if (value != null) {
          params[key] = value.toString();
        }
      });
      
      final uri = Uri.parse(_endpoint).replace(queryParameters: params);
      final response = await http.get(uri);
      if (response.statusCode < 400) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating wallet entry: $e');
      return false;
    }
  }
}
