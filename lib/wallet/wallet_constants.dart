const List<String> walletOwners = [
  'Kalyan',
  'Latha',
  'Anshika',
  'Amma',
  'Dad',
  'Chinnu',
  'Arshika',
  'Kartheek',
  'Srikanth',
  'Common Family',
];

const List<String> walletIdTypes = [
  'Aadhaar Card',
  'PAN Card',
  'NPS Card',
  'Driving License',
  'RC Book',
  'Passport',
  'Voter ID',
  'Other',
];

String formatIdNumber(String? raw) {
  if (raw == null) return '';
  // Keep alphanumeric IDs (like PAN, Passport, DL) as-is without spacing
  if (RegExp(r'[A-Za-z]').hasMatch(raw)) {
    return raw;
  }
  final cleaned = raw.replaceAll(RegExp(r'\D'), '');
  if (cleaned.isEmpty) return raw;
  final sb = StringBuffer();
  for (int i = 0; i < cleaned.length; i++) {
    if (i > 0 && i % 4 == 0) {
      sb.write(' ');
    }
    sb.write(cleaned[i]);
  }
  return sb.toString();
}

String cleanIdNumber(String? raw) {
  if (raw == null) return '';
  return raw.replaceAll(RegExp(r'\s+'), '');
}
