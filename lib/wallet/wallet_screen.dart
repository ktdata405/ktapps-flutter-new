import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core_utils.dart';
import '../core_ui_utils.dart';
import 'wallet_service.dart';
import 'wallet_constants.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletService _service = WalletService();
  final _formKey = GlobalKey<FormState>();

  String _selectedOwner = 'Kalyan';
  String _selectedType = 'credential';
  bool _loading = false;

  // Credential controllers
  final _bankNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _tPasswordController = TextEditingController();
  final _cardPinController = TextEditingController();
  String _channel = 'Both';
  String _bankStatus = 'Active';

  // ID controllers
  String _idType = 'Aadhaar Card';
  final _idNumberController = TextEditingController();
  final _idNameController = TextEditingController();
  final _customIdTypeController = TextEditingController();
  DateTime? _validFrom, _validTo;

  // Card controllers
  final _cardLabelController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  final _cardHolderController = TextEditingController();

  final List<String> _owners = walletOwners;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wallet', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'Secure records and access details',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Wallet report',
            onPressed: () => Navigator.pushNamed(context, '/report/wallet'),
            icon: const Icon(Icons.bar_chart_rounded),
          ),
          IconButton(
            tooltip: 'Home',
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            icon: const Icon(Icons.home_rounded),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: scheme.outlineVariant),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildIntroCard(),
                      const SizedBox(height: 20),
                      _buildOwnerSelector(),
                      const SizedBox(height: 20),
                      _buildTypeSelector(),
                      const SizedBox(height: 20),
                      _buildForm(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_loading) _buildLoader(),
        ],
      ),
    );
  }

  Widget _buildIntroCard() {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              child: const Icon(Icons.shield_rounded),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add a protected record',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose a folder and record type. Sensitive fields stay masked in reports.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: .75),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnerSelector() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wallet owner / folder',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedOwner,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.folder_shared_outlined),
                border: OutlineInputBorder(),
              ),
              items:
                  _owners
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
              onChanged: (v) => setState(() => _selectedOwner = v!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Record type', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TypeChip(
                    label: 'Bank',
                    isActive: _selectedType == 'credential',
                    color: Colors.cyanAccent,
                    onTap: () => setState(() => _selectedType = 'credential'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TypeChip(
                    label: 'IDs',
                    isActive: _selectedType == 'id_card',
                    color: Colors.indigoAccent,
                    onTap: () => setState(() => _selectedType = 'id_card'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TypeChip(
                    label: 'Cards',
                    isActive: _selectedType == 'card',
                    color: Colors.tealAccent,
                    onTap: () => setState(() => _selectedType = 'card'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          if (_selectedType == 'credential') _buildCredentialForm(),
          if (_selectedType == 'id_card') _buildIdForm(),
          if (_selectedType == 'card') _buildCardForm(),
          const SizedBox(height: 32),
          Row(
            children: [
              GestureDetector(
                onTap: _clearFormFields,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Record',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getTypeColor() {
    if (_selectedType == 'credential') return Colors.cyan.shade600;
    if (_selectedType == 'id_card') return Colors.indigo.shade600;
    return Colors.teal.shade600;
  }

  Widget _buildCredentialForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            isDark
                ? const Color(0xFF151A25).withValues(alpha: 0.7)
                : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bank Login Credentials',
            style: TextStyle(
              color: isDark ? Colors.cyanAccent : const Color(0xFF0E7490),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _Input(label: 'Bank Name', controller: _bankNameController),
          const SizedBox(height: 16),
          _Input(
            label: 'Username/Customer ID',
            controller: _usernameController,
          ),
          const SizedBox(height: 16),
          _Input(
            label: 'Login Password',
            controller: _passwordController,
            isPassword: true,
          ),
          const SizedBox(height: 16),
          _Input(
            label: 'T-Password/T-PIN',
            controller: _tPasswordController,
            isPassword: true,
          ),
          const SizedBox(height: 16),
          _buildDropdown('Web/Mobile App', _channel, [
            'Web',
            'Mobile App',
            'Both',
          ], (v) => setState(() => _channel = v!)),
          const SizedBox(height: 16),
          _Input(
            label: 'Card PIN',
            controller: _cardPinController,
            isPassword: true,
          ),
          const SizedBox(height: 16),
          _buildDropdown('Status', _bankStatus, [
            'Active',
            'Inactive',
            'Blocked',
          ], (v) => setState(() => _bankStatus = v!)),
        ],
      ),
    );
  }

  Widget _buildIdForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            isDark
                ? const Color(0xFF151A25).withValues(alpha: 0.7)
                : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ID Card Number',
            style: TextStyle(
              color: isDark ? Colors.indigoAccent : const Color(0xFF4338CA),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildDropdown('ID Type', _idType, walletIdTypes, (v) => setState(() => _idType = v!)),
          if (_idType == 'Other') ...[
            const SizedBox(height: 16),
            _Input(label: 'Enter Custom ID Type', controller: _customIdTypeController),
          ],
          const SizedBox(height: 16),
          _Input(label: 'ID Number', controller: _idNumberController),
          const SizedBox(height: 16),
          _Input(label: 'Name on ID (optional)', controller: _idNameController),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _DateBtn(
                  label: 'Valid From',
                  date: _validFrom,
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: getIndiaTime(),
                      firstDate: DateTime(1950),
                      lastDate: getIndiaTime(),
                    );
                    if (d != null) setState(() => _validFrom = d);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateBtn(
                  label: 'Valid To',
                  date: _validTo,
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: getIndiaTime(),
                      firstDate: DateTime(1950),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _validTo = d);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            isDark
                ? const Color(0xFF151A25).withValues(alpha: 0.7)
                : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Card Number + CVV',
            style: TextStyle(
              color: isDark ? Colors.tealAccent : const Color(0xFF0F766E),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _Input(label: 'Card Label', controller: _cardLabelController),
          const SizedBox(height: 16),
          _Input(
            label: 'Card Number',
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Input(
                  label: 'MM/YY',
                  controller: _cardExpiryController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Input(
                  label: 'CVV',
                  controller: _cardCvvController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Input(
            label: 'Card Holder Name (optional)',
            controller: _cardHolderController,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> opts,
    ValueChanged<String?> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color:
                isDark
                    ? Colors.black.withValues(alpha: 0.2)
                    : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black12,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
              items:
                  opts
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    Map<String, dynamic> payload = {
      'owner': _selectedOwner,
      'type': _selectedType,
    };

    if (_selectedType == 'credential') {
      payload.addAll({
        'title': _bankNameController.text,
        'textValue':
            'Username: ${_usernameController.text}\nPassword: ${_passwordController.text}\nT-PIN: ${_tPasswordController.text}\nChannel: $_channel\nPIN: ${_cardPinController.text}\nStatus: $_bankStatus',
        'credBankName': _bankNameController.text,
        'credUsername': _usernameController.text,
        'credLoginPassword': _passwordController.text,
        'credTPassOrPin': _tPasswordController.text,
        'credChannel': _channel,
        'credCardPin': _cardPinController.text,
        'credStatus': _bankStatus,
      });
    } else if (_selectedType == 'id_card') {
      final actualIdType = _idType == 'Other' ? _customIdTypeController.text.trim() : _idType;
      payload.addAll({
        'title': actualIdType.isEmpty ? 'Other ID' : actualIdType,
        'idType': actualIdType.isEmpty ? 'Other ID' : actualIdType,
        'idNumber': _idNumberController.text,
        'idName': _idNameController.text,
        if (_validFrom != null)
          'validFrom': DateFormat('yyyy-MM-dd').format(_validFrom!),
        if (_validTo != null)
          'validTo': DateFormat('yyyy-MM-dd').format(_validTo!),
      });
    } else {
      payload.addAll({
        'title': _cardLabelController.text,
        'cardLabel': _cardLabelController.text,
        'cardNumber': _cardNumberController.text,
        'cardExpiry': _cardExpiryController.text,
        'cardCvv': _cardCvvController.text,
        'cardHolder': _cardHolderController.text,
      });
    }

    setState(() => _loading = true);
    final ok = await _service.addEntry(payload);
    setState(() => _loading = false);

    if (ok) {
      if (!mounted) return;
      ktShowCustomToast(context, 'Record saved successfully!');
      _clearFormFields();
    } else {
      if (!mounted) return;
      ktShowCustomToast(context, 'Save failed.');
    }
  }

  void _clearFormFields() {
    _bankNameController.clear();
    _usernameController.clear();
    _passwordController.clear();
    _tPasswordController.clear();
    _cardPinController.clear();
    _idNumberController.clear();
    _idNameController.clear();
    _customIdTypeController.clear();
    _cardLabelController.clear();
    _cardNumberController.clear();
    _cardExpiryController.clear();
    _cardCvvController.clear();
    _cardHolderController.clear();
    setState(() {
      _validFrom = null;
      _validTo = null;
      _idType = 'Aadhaar Card';
    });
  }

  Widget _buildBgEffects() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [_getTypeColor().withValues(alpha: 0.3), Colors.transparent],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(
              _selectedType == 'credential'
                  ? Icons.account_balance
                  : _selectedType == 'id_card'
                  ? Icons.badge
                  : Icons.credit_card,
              color: _getTypeColor(),
            ),
            const SizedBox(width: 12),
            Text(
              'VAULT MODE: ${_selectedType.toUpperCase()}',
              style: TextStyle(
                color: _getTypeColor(),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildBackgroundOrbs() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          left: -100,
          child: _Orb(
            color: Colors.indigoAccent.withValues(alpha: 0.1),
            size: 400,
          ),
        ),
        Positioned(
          bottom: -100,
          right: -100,
          child: _Orb(
            color: Colors.cyanAccent.withValues(alpha: 0.1),
            size: 400,
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;
  const _TypeChip({
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color:
              isActive
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color:
                  isActive
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  const _Input({
    required this.label,
    required this.controller,
    this.isPassword = false,
    this.keyboardType,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: keyboardType,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor:
                isDark
                    ? Colors.black.withValues(alpha: 0.2)
                    : const Color(0xFFF1F5F9),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateBtn extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  const _DateBtn({
    required this.label,
    required this.date,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color:
                  isDark
                      ? Colors.black.withValues(alpha: 0.2)
                      : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black12,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: isDark ? Colors.white38 : Colors.black38,
                  size: 14,
                ),
                const SizedBox(width: 8),
                Text(
                  date != null ? ktFormatDate(date!) : 'Select',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  final Color color;
  final double size;
  const _Orb({required this.color, required this.size});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

class _GridBackground extends StatelessWidget {
  const _GridBackground();
  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _GridPainter());
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.01)
          ..strokeWidth = 1.0;
    const step = 40.0;
    for (double i = 0; i < size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
