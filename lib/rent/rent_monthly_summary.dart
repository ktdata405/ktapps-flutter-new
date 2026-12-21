import 'rent_models.dart';

class RentMonthlySummary {
  final String monthKey;
  final DateTime sortDate;
  double rentAmount = 0;
  double paidAmount = 0;
  double balanceAmount = 0;
  double powerBill = 0;
  double waterBill = 0;
  double adjustAmount = 0;
  double totalPaid = 0;
  int count = 0;
  List<RentRecord> records = [];

  RentMonthlySummary(this.monthKey, this.sortDate);
}
