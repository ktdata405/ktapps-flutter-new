import 'package:flutter/material.dart';

// ── Shared API URL ──────────────────────────────────────────────────────────
const cashewSheetUrl =
    'https://script.google.com/macros/s/AKfycbwG2kc9_ff2obY6_L3RuJE8psHpt7orKzm_zBCRTUbZkre2JOFthzFFEfFaRIpo1oR33g/exec';

// ── Shared Colors ────────────────────────────────────────────────────────────
const cashewBgDark = Color(0xFF070D18);
const cashewCardBg = Color(0xFF0E1627);
const cashewSlate800 = Color(0xFF1E293B);
const cashewPrimary = Color(0xFF6366F1);
const cashewSecondary = Color(0xFFA855F7);
const cashewEmerald = Color(0xFF10B981);
const cashewRose = Color(0xFFEF4444);
const cashewCyan = Color(0xFF19E3FF);
const cashewTextWhite = Colors.white;
const cashewTextGray400 = Color(0xFF94A3B8);
const cashewTextGray500 = Color(0xFF64748B);
const cashewBorderWhite10 = Color(0x1AFFFFFF);
const cashewBorderWhite8 = Color(0x14FFFFFF);
const cashewBorderWhite5 = Color(0x0DFFFFFF);
const cashewPanelBorder = Color(0x22FFFFFF);

// Report-specific (standardized or kept)
const cashewInk = Color(0xFF1F222A);
const cashewTealPanel = Color(0xFF1C4A57);
const cashewPanelBorderReport = Color(0x3DB2F5EA);

// ── Shared Data ─────────────────────────────────────────────────────────────
const cashewCategories = [
  'Select Category',
  'Home',
  'My Personal',
  'My Family',
  'For Latha',
  'Baby',
  'Credit Card',
  'Mutual Funds/Investments',
  'Lap EMI',
];

// ── Number formatting extension ────────────────────────────────────────────
extension CashewNumberFormat on double {
  String toLocaleString() {
    final formatted = toStringAsFixed(2);
    final parts = formatted.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    // Indian number formatting
    if (intPart.length <= 3) return '$intPart.$decPart';
    final lastThree = intPart.substring(intPart.length - 3);
    final rest = intPart.substring(0, intPart.length - 3);
    final withCommas = rest.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{2})+$)'),
      (m) => '${m[1]},',
    );
    return '$withCommas,$lastThree.$decPart';
  }
}
