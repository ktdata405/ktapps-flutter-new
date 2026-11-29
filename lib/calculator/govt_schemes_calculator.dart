import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core_utils.dart';
import '../core_constants.dart';
import 'calculator_components.dart';
import 'calculator_utils.dart';

class GovtSchemesCalculator extends StatefulWidget {
  const GovtSchemesCalculator({super.key});

  @override
  State<GovtSchemesCalculator> createState() => _GovtSchemesCalculatorState();
}

class _GovtSchemesCalculatorState extends State<GovtSchemesCalculator> {
  String _selectedTab = 'ssa';
  String _investMode = 'sip'; // 'sip' or 'lumpsum'

  final _investmentController = TextEditingController();
  final _ageController = TextEditingController();
  final _returnController = TextEditingController();
  final _tenureController = TextEditingController(text: '10');
  final _startYearController = TextEditingController(text: getIndiaTime().year.toString());

  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _returnController.text = _getDefaultRoiForScheme('ssa').toString();
  }

  double _getDefaultRoiForScheme(String scheme) {
    switch (scheme) {
      case 'ssa': return 8.2;
      case 'ppf': return 7.1;
      case 'nps': return 10.0;
      case 'mf': return 12.0;
      case 'nsc': return 7.7;
      case 'kvp': return 7.5;
      case 'scss': return 8.2;
      case 'pomis': return 7.4;
      case 'mssc': return 7.5;
      case 'apy': return 8.0;
      case 'sgb': return 10.5;
      case 'epf': return 8.25;
      case 'pmvvye': return 7.4;
      default: return 7.0;
    }
  }

  void _calculate() {
    final investment = double.tryParse(_investmentController.text.replaceAll(',', '')) ?? 0;
    if (investment <= 0) return;

    setState(() {
      switch (_selectedTab) {
        case 'ssa': _calculateSSA(investment); break;
        case 'ppf': _calculatePPF(investment); break;
        case 'nps': _calculateNPS(investment); break;
        case 'mf': _calculateMF(investment); break;
        case 'nsc': _calculateNSC(investment); break;
        case 'kvp': _calculateKVP(investment); break;
        case 'scss': _calculateSCSS(investment); break;
        case 'pomis': _calculatePOMIS(investment); break;
        case 'mssc': _calculateMSSC(investment); break;
        case 'apy': _calculateAPY(investment); break;
        case 'sgb': _calculateSGB(investment); break;
        case 'epf': _calculateEPF(investment); break;
        case 'pmvvye': _calculatePMVVY(investment); break;
      }
    });

    if (_result != null && mounted) {
      showCalcResultBottomSheet(
        context: context,
        title: _getSchemeTitle(_selectedTab),
        icon: Icons.account_balance,
        themeColor: ktOrange,
        resultWidget: _buildResults(context),
      );
    }
  }

  String _getSchemeTitle(String scheme) {
    switch (scheme) {
      case 'ssa': return 'Sukanya Samriddhi (SSA)';
      case 'ppf': return 'Public Provident Fund (PPF)';
      case 'nps': return 'National Pension System (NPS)';
      case 'mf': return 'Mutual Fund Calculation Result';
      case 'nsc': return 'National Savings Certificate';
      case 'kvp': return 'Kisan Vikas Patra';
      case 'scss': return 'Senior Citizens Scheme';
      case 'pomis': return 'Post Office Monthly Income';
      case 'mssc': return 'Mahila Samman Scheme';
      case 'apy': return 'Atal Pension Yojana (APY)';
      case 'sgb': return 'Sovereign Gold Bonds (SGB)';
      case 'epf': return 'Employees Provident Fund (EPF)';
      case 'pmvvye': return 'PM Vaya Vandana Yojana';
      default: return 'Investment Calculation';
    }
  }

  Widget _buildResults(BuildContext context) {
    if (_result == null) return const SizedBox.shrink();
    return CalcResultCard(
      title: 'Scheme Summary',
      children: [
        CalcResultRow(label: 'Total Investment', value: CalculatorUtils.formatCurrency(_result!['totalInvest'] ?? 0), color: ktTextGray400),
        CalcResultRow(label: 'Interest / Returns', value: CalculatorUtils.formatCurrency(_result!['interest'] ?? 0), color: ktOrange),
        CalcResultRow(label: 'Maturity Value', value: CalculatorUtils.formatCurrency(_result!['maturity'] ?? 0), color: ktEmerald),
        CalcResultRow(label: 'Rate of Return (ROI)', value: _result!['roi'] ?? '', color: ktCyan),
        CalcResultRow(label: 'Investment Mode', value: _result!['investType'] ?? '', color: ktTextWhite),
        if (_result!['tenure'] != null)
          CalcResultRow(label: 'Tenure / Duration', value: _result!['tenure'], color: ktSecondary),
        if (_result!['monthly'] != null)
          CalcResultRow(label: 'Monthly Payout', value: CalculatorUtils.formatCurrency(_result!['monthly']), color: ktCyan),
        if (_result!['quarterly'] != null)
          CalcResultRow(label: 'Quarterly Payout', value: CalculatorUtils.formatCurrency(_result!['quarterly']), color: ktCyan),
        if (_result!['year'] != null)
          CalcResultRow(label: 'Maturity Year', value: _result!['year'].toString(), color: ktEmerald),
      ],
    );
  }

  void _calculateSSA(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 8.2;
    int startYear = int.tryParse(_startYearController.text.replaceAll(',', '')) ?? getIndiaTime().year;
    double annualDeposit = _investMode == 'sip' ? invest * 12 : invest;
    double totalInvest = 0, balance = 0;
    for (int i = 0; i < 21; i++) {
      if (i < 15) { balance += annualDeposit; totalInvest += annualDeposit; }
      balance += (balance * rate) / 100;
    }
    _result = {
      'roi': '$rate% p.a.',
      'investType': _investMode == 'sip' ? 'Monthly SIP (₹${CalculatorUtils.formatGrouped(invest)}/mo)' : 'Annual LumpSum',
      'totalInvest': totalInvest,
      'interest': balance - totalInvest,
      'maturity': balance,
      'year': startYear + 21,
    };
  }

  void _calculatePPF(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 7.1;
    const duration = 15;
    double annualDeposit = _investMode == 'sip' ? invest * 12 : invest;
    double balance = 0;
    for (int i = 0; i < duration; i++) { balance += annualDeposit; balance += (balance * rate) / 100; }
    _result = {
      'roi': '$rate% p.a.',
      'investType': _investMode == 'sip' ? 'Monthly SIP (₹${CalculatorUtils.formatGrouped(invest)}/mo)' : 'Annual LumpSum',
      'totalInvest': annualDeposit * duration,
      'interest': balance - (annualDeposit * duration),
      'maturity': balance,
      'tenure': '15 Years',
    };
  }

  void _calculateNPS(double invest) {
    int age = int.tryParse(_ageController.text.replaceAll(',', '')) ?? 30;
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 10.0;
    int years = 60 - age;
    if (years <= 0) years = 1;

    if (_investMode == 'sip') {
      int months = years * 12;
      double r = rate / 12 / 100;
      double maturity = invest * ((math.pow(1 + r, months) - 1) / r) * (1 + r);
      double totalInvest = invest * months;
      _result = {
        'roi': '$rate% p.a.',
        'investType': 'Monthly SIP (₹${CalculatorUtils.formatGrouped(invest)}/mo)',
        'totalInvest': totalInvest,
        'interest': maturity - totalInvest,
        'maturity': maturity,
        'tenure': '$years Years till retirement',
      };
    } else {
      double annualDeposit = invest;
      double balance = 0;
      for (int i = 0; i < years; i++) {
        balance += annualDeposit;
        balance += (balance * rate) / 100;
      }
      _result = {
        'roi': '$rate% p.a.',
        'investType': 'Annual LumpSum',
        'totalInvest': annualDeposit * years,
        'interest': balance - (annualDeposit * years),
        'maturity': balance,
        'tenure': '$years Years till retirement',
      };
    }
  }

  void _calculateMF(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 12.0;
    int years = int.tryParse(_tenureController.text.replaceAll(',', '')) ?? 10;
    if (years <= 0) years = 1;

    if (_investMode == 'sip') {
      int months = years * 12;
      double r = rate / 12 / 100;
      double maturity = invest * ((math.pow(1 + r, months) - 1) / r) * (1 + r);
      double totalInvest = invest * months;
      _result = {
        'roi': '$rate% p.a.',
        'investType': 'Monthly SIP (₹${CalculatorUtils.formatGrouped(invest)}/mo)',
        'totalInvest': totalInvest,
        'interest': maturity - totalInvest,
        'maturity': maturity,
        'tenure': '$years Years ($months Months)',
      };
    } else {
      double maturity = invest * math.pow(1 + rate / 100, years);
      _result = {
        'roi': '$rate% p.a.',
        'investType': 'One-time LumpSum',
        'totalInvest': invest,
        'interest': maturity - invest,
        'maturity': maturity,
        'tenure': '$years Years',
      };
    }
  }

  void _calculateNSC(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 7.7;
    const years = 5;
    double maturity = invest * math.pow(1 + rate / 100, years);
    _result = {'roi': '$rate% p.a.', 'investType': 'LumpSum', 'totalInvest': invest, 'interest': maturity - invest, 'maturity': maturity, 'tenure': '5 Years'};
  }

  void _calculateKVP(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 7.5;
    double maturity = invest * math.pow(1 + rate / 100, 115 / 12);
    _result = {'roi': '$rate% p.a.', 'investType': 'LumpSum', 'totalInvest': invest, 'interest': maturity - invest, 'maturity': maturity, 'tenure': '115 Months (9y 7m)'};
  }

  void _calculateSCSS(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 8.2;
    const years = 5;
    double quarterly = (invest * rate / 100) / 4;
    _result = {'roi': '$rate% p.a.', 'investType': 'LumpSum', 'totalInvest': invest, 'interest': quarterly * 4 * years, 'maturity': invest, 'quarterly': quarterly, 'tenure': '5 Years'};
  }

  void _calculatePOMIS(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 7.4;
    double monthly = (invest * rate / 100) / 12;
    _result = {'roi': '$rate% p.a.', 'investType': 'LumpSum', 'totalInvest': invest, 'interest': monthly * 60, 'maturity': invest, 'monthly': monthly, 'tenure': '5 Years'};
  }

  void _calculateMSSC(double invest) {
    double rate = double.tryParse(_returnController.text.replaceAll(',', '')) ?? 7.5;
    const years = 2;
    double maturity = invest * math.pow(1 + (rate / 4) / 100, years * 4);
    _result = {'roi': '$rate% p.a.', 'investType': 'LumpSum', 'totalInvest': invest, 'interest': maturity - invest, 'maturity': maturity, 'tenure': '2 Years'};
  }

  void _calculateAPY(double invest) {
    double rate = 8.0;
    int years = 20;
    double maturity = invest * math.pow(1 + rate / 100, years);
    _result = {'roi': '$rate% p.a.', 'investType': 'Monthly Contribution', 'totalInvest': invest * 12 * years, 'interest': maturity - (invest * 12 * years), 'maturity': maturity, 'tenure': 'Guaranteed Pension at Age 60'};
  }

  void _calculateSGB(double invest) {
    double totalRate = 10.5;
    const years = 8;
    double maturity = invest * math.pow(1 + totalRate / 100, years);
    _result = {'roi': '2.5% interest + Gold appreciation (~10.5%)', 'investType': 'LumpSum', 'totalInvest': invest, 'interest': maturity - invest, 'maturity': maturity, 'tenure': '8 Years'};
  }

  void _calculateEPF(double invest) {
    double rate = 8.25;
    int years = 20;
    int months = years * 12;
    double r = rate / 12 / 100;
    double maturity = invest * ((math.pow(1 + r, months) - 1) / r) * (1 + r);
    _result = {'roi': '$rate% p.a.', 'investType': 'Monthly Contribution', 'totalInvest': invest * months, 'interest': maturity - (invest * months), 'maturity': maturity, 'tenure': '$years Years'};
  }

  void _calculatePMVVY(double invest) {
    double rate = 7.4;
    const years = 10;
    double monthly = (invest * rate / 100) / 12;
    _result = {'roi': '$rate% p.a.', 'investType': 'LumpSum Purchase', 'totalInvest': invest, 'interest': monthly * 12 * years, 'maturity': invest, 'monthly': monthly, 'tenure': '10 Years'};
  }

  void _clear() {
    setState(() {
      _investmentController.clear();
      _ageController.clear();
      _returnController.text = _getDefaultRoiForScheme(_selectedTab).toString();
      _tenureController.text = '10';
      _result = null;
    });
  }

  Widget _buildRoiBadge() {
    double currentRate = double.tryParse(_returnController.text) ?? _getDefaultRoiForScheme(_selectedTab);
    String roiText = '$currentRate% p.a.';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ktOrange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ktOrange.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: ktOrange, size: 16),
              const SizedBox(width: 6),
              Text(
                'Rate of Interest (ROI)',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark ? ktTextWhite : Colors.black87,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ktOrange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              roiText,
              style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  void _showSchemeInfoBottomSheet(BuildContext context) {
    Map<String, String> info = _getSchemeDetailedInfo(_selectedTab);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final urlStr = info['url'] ?? 'https://www.india.gov.in';

    showCalcResultBottomSheet(
      context: context,
      title: info['title'] ?? 'Scheme Information',
      icon: Icons.info_outline_rounded,
      themeColor: ktOrange,
      resultWidget: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? ktBorderWhite10 : Colors.black.withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'COMPREHENSIVE SCHEME OVERVIEW',
              style: TextStyle(
                color: isDark ? ktTextWhite : Colors.black87,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoSection('Objective', info['objective'] ?? '', ktTextWhite, isDark),
            const Divider(color: ktBorderWhite5, height: 20),
            _buildInfoSection('Eligibility', info['eligibility'] ?? '', ktCyan, isDark),
            const Divider(color: ktBorderWhite5, height: 20),
            _buildInfoSection('Interest / Returns', info['returns'] ?? '', ktOrange, isDark),
            const Divider(color: ktBorderWhite5, height: 20),
            _buildInfoSection('Tax Benefits', info['tax'] ?? '', ktEmerald, isDark),
            const Divider(color: ktBorderWhite5, height: 20),
            _buildInfoSection('Tenure / Lock-in', info['tenure'] ?? '', ktSecondary, isDark),
            const Divider(color: ktBorderWhite5, height: 20),
            _buildInfoSection('Min / Max Investment', info['limits'] ?? '', ktRose, isDark),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                final uri = Uri.parse(urlStr);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.open_in_new_rounded, size: 16, color: Colors.black),
              label: const Text('Open Official Web Portal', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: ktOrange,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String label, String detail, Color labelColor, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: labelColor,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          detail,
          style: TextStyle(
            color: isDark ? ktTextWhite.withValues(alpha: 0.9) : Colors.black87,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Map<String, String> _getSchemeDetailedInfo(String scheme) {
    switch (scheme) {
      case 'ssa':
        return {
          'title': 'Sukanya Samriddhi Account (SSA)',
          'objective': 'Government-backed savings scheme for girl child under Beti Bachao Beti Padhao campaign. Designed to build a fund for future education and marriage expenses.',
          'eligibility': 'Opened by parents or legal guardians for a girl child below 10 years of age. Maximum 2 accounts permitted per family (extendable for twins/triplets).',
          'returns': '8.2% p.a. Compounded annually, notified and revised quarterly by the Ministry of Finance, Government of India.',
          'tax': 'Exempt-Exempt-Exempt (EEE) status: Contributions qualify for 80C deduction, and interest earned plus maturity proceeds are 100% tax-free.',
          'tenure': '21 years from the date of account opening, or until the girl child gets married after attaining 18 years of age.',
          'limits': 'Minimum deposit of ₹250 and maximum ₹1.5 Lakh per financial year.',
          'url': 'https://www.indiapost.gov.in/Financial/Pages/Content/Sukanya-Samriddhi-Account.aspx',
        };
      case 'ppf':
        return {
          'title': 'Public Provident Fund (PPF)',
          'objective': 'Long-term sovereign-backed retirement and tax-saving investment vehicle offering secure wealth accumulation.',
          'eligibility': 'Resident Indian individuals. Only one account can be opened per individual (minor accounts operated by guardians).',
          'returns': '7.1% p.a. Compounded annually, guaranteed by the Central Government of India.',
          'tax': 'Eligible for tax deductions under Section 80C up to ₹1.5 Lakhs per year. Interest and maturity amount are entirely tax-free.',
          'tenure': '15 years. Can be extended indefinitely in blocks of 5 years with or without additional contributions.',
          'limits': 'Minimum ₹500 and maximum ₹1.5 Lakh per financial year.',
          'url': 'https://www.indiapost.gov.in/Financial/Pages/Content/Public-Provident-Fund.aspx',
        };
      case 'nps':
        return {
          'title': 'National Pension System (NPS)',
          'objective': 'Voluntary, long-term retirement savings scheme regulated by PFRDA to provide regular pension income post-retirement.',
          'eligibility': 'All Indian citizens (resident and non-resident) aged between 18 and 70 years.',
          'returns': 'Market-linked returns averaging ~9% to 12% p.a. across diversified asset classes (Equity, Corporate Bonds, Government Securities).',
          'tax': 'Tax deductions up to ₹1.5 Lakhs under Section 80C + additional exclusive tax deduction up to ₹50,000 under Section 80CCD(1B).',
          'tenure': 'Active until age 60, with provisions for partial withdrawals after 3 years for specific purposes.',
          'limits': 'Minimum ₹500 per contribution for Tier-I accounts. No upper investment limit.',
          'url': 'https://www.npstrust.org.in/',
        };
      case 'mf':
        return {
          'title': 'Mutual Funds (SIP / LumpSum)',
          'objective': 'Professional wealth creation and capital appreciation through professionally managed portfolios of equity, debt, and hybrid assets.',
          'eligibility': 'Resident individuals, NRIs, and institutional investors completing mandatory KYC verification.',
          'returns': 'Market-linked variable returns historical averages ranging from 10% to 16%+ p.a. depending on fund category.',
          'tax': 'LTCG above ₹1.25 Lakhs per financial year taxed at 12.5%; STCG taxed at 20% for equity-oriented funds.',
          'tenure': 'Highly flexible with no mandatory lock-in period (except ELSS tax-saver funds which have a 3-year lock-in).',
          'limits': 'Minimum ₹100 per month for SIP. No maximum investment limit.',
          'url': 'https://www.amfiindia.com/',
        };
      case 'nsc':
        return {
          'title': 'National Savings Certificate (NSC)',
          'objective': 'Fixed-income tax-saving investment scheme issued through Indian Post Offices with government backing.',
          'eligibility': 'Resident Indian individuals. Joint accounts and accounts on behalf of minors are permitted.',
          'returns': '7.7% p.a. Compounded annually and reinvested automatically, payable upon maturity.',
          'tax': 'Qualifies for Section 80C tax deduction up to ₹1.5 Lakhs. Accumulated interest is deemed reinvested and taxable as per slab.',
          'tenure': 'Fixed lock-in period of 5 years.',
          'limits': 'Minimum deposit of ₹1,000 with no maximum investment ceiling.',
          'url': 'https://www.indiapost.gov.in/Financial/Pages/Content/National-Savings-Certificate.aspx',
        };
      case 'kvp':
        return {
          'title': 'Kisan Vikas Patra (KVP)',
          'objective': 'Small savings certificate scheme designed specifically to double invested principal over a fixed duration.',
          'eligibility': 'Resident Indian adults. Can be purchased individually or jointly, or on behalf of minors.',
          'returns': '7.5% p.a. compounded annually, doubling the principal amount in 115 months.',
          'tax': 'Does not qualify for Section 80C tax deductions. Interest earned is fully taxable according to income slab.',
          'tenure': '115 Months (9 Years and 7 Months).',
          'limits': 'Minimum ₹1,000 investment with no upper limit.',
          'url': 'https://www.indiapost.gov.in/Financial/Pages/Content/Kisan-Vikas-Patra.aspx',
        };
      case 'scss':
        return {
          'title': 'Senior Citizens Savings Scheme (SCSS)',
          'objective': 'High-security government-backed retirement income scheme providing regular quarterly payouts for senior citizens.',
          'eligibility': 'Individuals aged 60 and above, or 55+ for superannuation retirees, and 50+ for retired defense personnel.',
          'returns': '8.2% p.a. payable quarterly directly to the investor’s savings account.',
          'tax': 'Eligible for Section 80C deduction up to ₹1.5 Lakhs. Interest is fully taxable if total annual interest exceeds ₹50,000.',
          'tenure': '5 years, extendable once by an additional block of 3 years.',
          'limits': 'Minimum ₹1,000 and maximum ₹30 Lakhs per individual.',
          'url': 'https://www.indiapost.gov.in/Financial/Pages/Content/Senior-Citizen-Savings-Scheme.aspx',
        };
      case 'pomis':
        return {
          'title': 'Post Office Monthly Income Scheme (POMIS)',
          'objective': 'Provides a stable, guaranteed monthly income stream on lump-sum deposits made at post offices.',
          'eligibility': 'Resident Indian individuals. Joint accounts (up to 3 adults) and minor accounts managed by guardians allowed.',
          'returns': '7.4% p.a. calculated annually and disbursed on a monthly basis.',
          'tax': 'No Section 80C tax deduction benefits. Monthly payout interest is taxable as per individual tax slab.',
          'tenure': '5 years fixed lock-in period.',
          'limits': 'Minimum ₹1,000 and maximum ₹9 Lakhs for single accounts or ₹15 Lakhs for joint accounts.',
          'url': 'https://www.indiapost.gov.in/Financial/Pages/Content/Post-Office-Monthly-Income-Scheme.aspx',
        };
      case 'mssc':
        return {
          'title': 'Mahila Samman Savings Certificate (MSSC)',
          'objective': 'One-time small savings scheme introduced to honor and empower women and girls financially.',
          'eligibility': 'Women investors or guardians acting on behalf of a minor girl child.',
          'returns': '7.5% p.a. compounded quarterly with flexible partial withdrawal options after 1 year.',
          'tax': 'Subject to regular income tax slab rates; no special tax exemptions apply.',
          'tenure': 'Fixed lock-in period of 2 years.',
          'limits': 'Minimum ₹1,000 and maximum ₹2 Lakhs per account.',
          'url': 'https://www.indiapost.gov.in/',
        };
      case 'apy':
        return {
          'title': 'Atal Pension Yojana (APY)',
          'objective': 'Guaranteed social security pension scheme focused on workers in the unorganized sector.',
          'eligibility': 'All Indian citizens aged between 18 and 40 years holding a valid bank savings account.',
          'returns': 'Guaranteed fixed monthly pension ranging from ₹1,000 to ₹5,000 upon reaching age 60.',
          'tax': 'Eligible for income tax deductions under Section 80CCD.',
          'tenure': 'Contributions continue until age 60.',
          'limits': 'Monthly contribution varies based on entry age and chosen pension tier.',
          'url': 'https://www.npscra.nsdl.co.in/atal-pension-yojana.php',
        };
      case 'sgb':
        return {
          'title': 'Sovereign Gold Bonds (SGB)',
          'objective': 'Government securities denominated in grams of gold, providing a safe alternative to holding physical gold.',
          'eligibility': 'Resident Indian individuals, HUFs, trusts, universities, and charitable institutions.',
          'returns': 'Fixed 2.5% p.a. interest paid semi-annually + capital appreciation linked to market gold prices.',
          'tax': 'Capital gains tax is 100% exempt if held until maturity (8 years). Tradable on stock exchanges.',
          'tenure': '8 years, with an official exit option starting from the 5th year.',
          'limits': 'Minimum 1 gram and maximum 4 kg per financial year for individuals.',
          'url': 'https://www.rbi.org.in/',
        };
      case 'epf':
        return {
          'title': "Employees' Provident Fund (EPF)",
          'objective': 'Mandatory retirement savings scheme for salaried employees managed by the EPFO.',
          'eligibility': 'Salaried employees in covered establishments earning basic wages above statutory thresholds.',
          'returns': '~8.25% p.a. declared annually by the Central Board of Trustees, EPFO.',
          'tax': 'Exempt-Exempt-Exempt (EEE) status provided continuous service is maintained for at least 5 years.',
          'tenure': 'Until retirement at age 58 or resignation.',
          'limits': '12% of basic salary + DA contributed monthly by both employee and employer.',
          'url': 'https://www.epfindia.gov.in/',
        };
      case 'pmvvye':
        return {
          'title': 'Pradhan Mantri Vaya Vandana Yojana (PMVVY)',
          'objective': 'Subsidized pension scheme for senior citizens offering assured return payouts backed by LIC and Govt.',
          'eligibility': 'Senior citizens aged 60 years and above.',
          'returns': '7.4% p.a. payable monthly or annually for guaranteed income.',
          'tax': 'Interest earned is taxable as per income tax rules; no principal tax deduction.',
          'tenure': '10 years.',
          'limits': 'Maximum investment limit of ₹15 Lakhs per senior citizen.',
          'url': 'https://www.licindia.in/',
        };
      default:
        return {
          'title': 'Government Scheme',
          'objective': 'Government-backed secure financial savings and welfare scheme.',
          'eligibility': 'Resident Indian citizens.',
          'returns': 'Government notified secure returns.',
          'tax': 'Subject to prevailing Income Tax Act provisions.',
          'tenure': 'Varies by scheme guidelines.',
          'limits': 'As per official notifications.',
          'url': 'https://www.india.gov.in/',
        };
    }
  }

  Widget _buildSchemeObservations() {
    late String title;
    late String observation;
    late IconData icon;

    switch (_selectedTab) {
      case 'ssa':
        title = 'Sukanya Samriddhi Account (SSA)';
        observation = 'High-interest government savings scheme for girl child education & marriage. Lock-in 21 years (deposit for 15 years).';
        icon = Icons.child_care_rounded;
        break;
      case 'ppf':
        title = 'Public Provident Fund (PPF)';
        observation = 'Guaranteed tax-free long-term savings scheme under Section 80C. 15-year tenure with extension options.';
        icon = Icons.savings_rounded;
        break;
      case 'nps':
        title = 'National Pension System (NPS)';
        observation = 'Market-linked voluntary pension system for long-term retirement planning with additional 80CCD(1B) tax benefits.';
        icon = Icons.account_balance_wallet_rounded;
        break;
      case 'mf':
        title = 'Mutual Funds (SIP / LumpSum)';
        observation = 'Wealth creation scheme through systematic investment (SIP) or one-time lump sum in equity & debt mutual funds.';
        icon = Icons.show_chart_rounded;
        break;
      case 'nsc':
        title = 'National Savings Certificate (NSC)';
        observation = 'Fixed income post office savings scheme with 5-year lock-in period and annual compounded interest.';
        icon = Icons.verified_user_rounded;
        break;
      case 'kvp':
        title = 'Kisan Vikas Patra (KVP)';
        observation = 'Doubles your investment amount in 115 months (9 years 7 months) with government-backed security.';
        icon = Icons.eco_rounded;
        break;
      case 'scss':
        title = 'Senior Citizens Savings Scheme (SCSS)';
        observation = 'Quarterly interest payout scheme for senior citizens aged 60+. 5-year tenure with high safety.';
        icon = Icons.elderly_rounded;
        break;
      case 'pomis':
        title = 'Post Office Monthly Income Scheme (POMIS)';
        observation = 'Provides steady monthly income payout on fixed deposit for a 5-year tenure.';
        icon = Icons.payments_rounded;
        break;
      case 'mssc':
        title = 'Mahila Samman Savings Certificate (MSSC)';
        observation = 'Special 2-year deposit scheme for women and girl children with partial withdrawal facility.';
        icon = Icons.female_rounded;
        break;
      case 'apy':
        title = 'Atal Pension Yojana (APY)';
        observation = 'Guaranteed pension scheme for unorganized sector workers with fixed monthly pension at age 60.';
        icon = Icons.security_rounded;
        break;
      case 'sgb':
        title = 'Sovereign Gold Bonds (SGB)';
        observation = 'Government securities in grams of gold offering 2.5% fixed interest plus gold price appreciation.';
        icon = Icons.monetization_on_rounded;
        break;
      case 'epf':
        title = "Employees' Provident Fund (EPF)";
        observation = 'Mandatory retirement savings scheme for salaried employees with tax-free returns under EEE.';
        icon = Icons.work_rounded;
        break;
      case 'pmvvye':
        title = 'Pradhan Mantri Vaya Vandana Yojana (PMVVY)';
        observation = 'Pension scheme for senior citizens aged 60+ providing assured returns for 10 years.';
        icon = Icons.card_giftcard_rounded;
        break;
      default:
        title = 'Government Scheme';
        observation = 'Government backed savings scheme offering secure returns.';
        icon = Icons.account_balance_rounded;
    }

    return InkWell(
      onTap: () => _showSchemeInfoBottomSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ktOrange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ktOrange.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: ktOrange, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark ? ktTextWhite : Colors.black87,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: ktOrange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Text('Details', style: TextStyle(color: ktOrange, fontSize: 10, fontWeight: FontWeight.bold)),
                      SizedBox(width: 3),
                      Icon(Icons.open_in_new_rounded, size: 10, color: ktOrange),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              observation,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? ktTextWhite.withValues(alpha: 0.75)
                    : Colors.black87.withValues(alpha: 0.8),
                fontSize: 11,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isSipApplicable => ['ssa', 'ppf', 'nps', 'mf', 'epf', 'apy'].contains(_selectedTab);

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ktBorderWhite5,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeBtn(
              label: 'Monthly SIP',
              icon: Icons.repeat_rounded,
              isActive: _investMode == 'sip',
              onTap: () => setState(() {
                _investMode = 'sip';
                _result = null;
              }),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeBtn(
              label: 'LumpSum / Annual',
              icon: Icons.account_balance_wallet_outlined,
              isActive: _investMode == 'lumpsum',
              onTap: () => setState(() {
                _investMode = 'lumpsum';
                _result = null;
              }),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String investLabel = 'Investment Amount';
    if (_isSipApplicable) {
      investLabel = _investMode == 'sip' ? 'SIP' : 'LumpSum';
    }

    return CalcBaseLayout(
      title: 'Govt Schemes',
      inputs: [
        _buildTabs(),
        _buildSchemeObservations(),
        if (_isSipApplicable) ...[
          const SizedBox(height: 16),
          _buildModeToggle(),
        ],
        const SizedBox(height: 16),
        _buildRoiBadge(),
        const SizedBox(height: 16),
        CalcInput(
          label: investLabel,
          controller: _investmentController,
          hint: _investMode == 'sip' ? 'e.g. 5,000' : 'e.g. 50,000',
          prefix: const Icon(Icons.currency_rupee, size: 20, color: ktTextGray400),
          isCurrency: true,
        ),
        CalcInput(
          label: "ROI % (p.a.)",
          controller: _returnController,
          hint: _getDefaultRoiForScheme(_selectedTab).toString(),
          onChanged: (v) => setState(() {}),
          suffix: const Padding(padding: EdgeInsets.all(12), child: Text('%', style: TextStyle(color: ktTextGray400))),
        ),
        if (_selectedTab == 'ssa') ...[
          CalcInput(label: "Girl's Present Age", controller: _ageController, hint: 'e.g. 5'),
          CalcInput(label: "Start Year", controller: _startYearController, hint: '2024'),
        ],
        if (_selectedTab == 'nps' || _selectedTab == 'apy') ...[
          CalcInput(label: "Current Age", controller: _ageController, hint: 'e.g. 30'),
        ],
        if (_selectedTab == 'mf' || _selectedTab == 'epf') ...[
          CalcInput(
            label: "Investment Tenure (Years)",
            controller: _tenureController,
            hint: '10',
          ),
        ],
      ],
      actions: [
        CalcButton(label: 'Reset', icon: Icons.refresh, color: ktBorderWhite5, onPressed: _clear),
        CalcButton(label: 'Calculate', icon: Icons.calculate, color: ktOrange, onPressed: _calculate),
      ],
    );
  }

  Widget _buildTabs() {
    final allSchemes = [
      {'id': 'ssa', 'name': 'SSA'},
      {'id': 'ppf', 'name': 'PPF'},
      {'id': 'nps', 'name': 'NPS'},
      {'id': 'mf', 'name': 'MF'},
      {'id': 'nsc', 'name': 'NSC'},
      {'id': 'kvp', 'name': 'KVP'},
      {'id': 'scss', 'name': 'SCSS'},
      {'id': 'pomis', 'name': 'POMIS'},
      {'id': 'mssc', 'name': 'MSSC'},
      {'id': 'apy', 'name': 'APY'},
      {'id': 'sgb', 'name': 'SGB'},
      {'id': 'epf', 'name': 'EPF'},
      {'id': 'pmvvye', 'name': 'PMVVY'},
    ];

    final row1 = allSchemes.sublist(0, 5);
    final row2 = allSchemes.sublist(5, 10);
    final row3 = allSchemes.sublist(10);

    Widget buildChip(Map<String, String> s) {
      final isSelected = _selectedTab == s['id'];
      return ChoiceChip(
        label: Text(
          s['name']!,
          style: TextStyle(
            color: isSelected ? Colors.black : ktTextGray400,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
        selected: isSelected,
        onSelected: (v) {
          if (v) {
            setState(() {
              _selectedTab = s['id']!;
              _returnController.text = _getDefaultRoiForScheme(s['id']!).toString();
              _result = null;
              _clear();
            });
          }
        },
        selectedColor: ktOrange,
        backgroundColor: ktBorderWhite5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: row1.map((s) => Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: buildChip(s),
              )).toList(),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: row2.map((s) => Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: buildChip(s),
              )).toList(),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: row3.map((s) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: buildChip(s),
              )).toList(),
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: allSchemes.map((s) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: buildChip(s),
        )).toList(),
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _ModeBtn({required this.label, required this.icon, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? ktOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: isActive ? Colors.black : (isDark ? ktTextGray400 : Colors.black54)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.black : (isDark ? ktTextGray400 : Colors.black54),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
