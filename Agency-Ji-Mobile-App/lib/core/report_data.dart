import 'db.dart';
import 'store.dart';
import 'util.dart';

class ReportTable {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String> notes;
  ReportTable(this.title, this.headers, this.rows, {this.notes = const []});
}

class DateRange {
  final DateTime from, to; // inclusive
  const DateRange(this.from, this.to);
  bool has(String? s) {
    final d = parseDate(s);
    return d != null && !d.isBefore(from) && !d.isAfter(to);
  }

  String get label => '${fmtDate(dateStr(from))} to ${fmtDate(dateStr(to))}';
}

String _n(num v) => v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
String d(Rec x, String k) => x.s(k).isEmpty ? '' : fmtDate(x.s(k));

/// The reports of the requirements document. Every figure is calculated from the recorded data, not typed in.
const reportNames = ['Bookings and margin', 'Customer balances', 'Supplier payables', 'Receipts', 'Enquiry pipeline', 'Passport and visa expiry', 'Tour feedback'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Bookings and margin':
      final rows = [for (final x in await Store.sorted(tBooking)) if (r.has(x.s('travelDate')) && (x.s('status') != 'Cancelled')) [x.s('no'), x.s('customer'), x.s('kind'), x.s('destination'), d(x, 'travelDate'), x.s('sellPrice'), x.s('cost'), x.s('margin')]];
      return ReportTable(name, ['Booking', 'Customer', 'Type', 'Destination', 'Travel', 'Selling', 'Cost', 'Margin'], rows, notes: []);
    case 'Customer balances':
      final rows = [for (final x in await Store.sorted(tBooking)) if (r.has(x.s('travelDate')) && (x.s('status') != 'Cancelled' && num_(x, 'balance') > 0.5)) [x.s('no'), x.s('customer'), x.s('mobile'), d(x, 'travelDate'), x.s('sellPrice'), x.s('paid'), x.s('balance')]];
      return ReportTable(name, ['Booking', 'Customer', 'Mobile', 'Travel', 'Selling', 'Received', 'Balance'], rows, notes: []);
    case 'Supplier payables':
      final rows = [for (final x in await Store.sorted(tPayable)) if (r.has(x.s('dueDate')) && (x.s('status') == 'Due')) [x.s('supplierName'), x.s('bookingName'), x.s('amount'), d(x, 'dueDate')]];
      return ReportTable(name, ['Supplier', 'Booking', 'Amount', 'Due'], rows, notes: []);
    case 'Receipts':
      final rows = [for (final x in await Store.sorted(tPayment)) if (r.has(x.s('date'))) [x.s('no'), d(x, 'date'), x.s('customer'), x.s('kind'), x.s('mode'), x.s('amount')]];
      return ReportTable(name, ['Receipt', 'Date', 'Customer', 'Type', 'Mode', 'Amount'], rows, notes: []);
    case 'Enquiry pipeline':
      final rows = [for (final x in await Store.sorted(tEnquiry)) if (r.has(x.s('followUp'))) [x.s('customer'), x.s('mobile'), x.s('destination'), x.s('budget'), d(x, 'followUp'), x.s('status')]];
      return ReportTable(name, ['Customer', 'Mobile', 'Destination', 'Budget', 'Follow-up', 'Status'], rows, notes: []);
    case 'Passport and visa expiry':
      final rows = [for (final x in await Store.sorted(tTraveller)) if (r.has(x.s('passportExpiry'))) [x.s('name'), x.s('bookingName'), d(x, 'travelDate'), d(x, 'passportExpiry'), d(x, 'visaExpiry'), travellerAlert(x) == 3 ? 'Check' : '']];
      return ReportTable(name, ['Traveller', 'Booking', 'Travel', 'Passport expiry', 'Visa expiry', 'Problem'], rows, notes: []);
    case 'Tour feedback':
      final rows = [for (final x in await Store.sorted(tTour)) if (true) [x.s('bookingName'), x.s('guide'), x.s('rating'), x.s('feedback')]];
      return ReportTable(name, ['Booking', 'Guide', 'Rating', 'Feedback'], rows, notes: []);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
