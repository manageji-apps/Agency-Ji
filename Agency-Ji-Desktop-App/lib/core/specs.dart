import 'package:flutter/material.dart';

import 'app_state.dart';
import 'db.dart';
import 'perms.dart';
import 'store.dart';
import 'util.dart';
import '../widgets.dart';

// ====================================================================== record types
const tUnit = 'unit'; // branch / department: the scope a person is assigned to
const tEnquiry = 'enquiry';
const tQuote = 'quote';
const tBooking = 'booking';
const tSupplier = 'supplier';
const tPayment = 'payment';
const tPayable = 'payable';
const tTraveller = 'traveller';
const tTour = 'tour';
const tAudit = 'audit';
const tSettings = 'settings';
const entityTypes = {tUnit, tEnquiry, tQuote, tBooking, tSupplier, tPayment, tPayable, tTraveller, tTour, tAudit, tSettings};
/// Types where the newest write simply wins (no conflict dialog).
const lastWriterWinsTypes = {tAudit, tSettings};
/// Types that must reach a new device before the records that refer to them.
const syncFirstTypes = {tUnit, tSupplier, tBooking};

// ====================================================================== field model
enum FT { text, multiline, number, money, date, time, choice, ref, multiref, flag, phone, email }

class Fld {
  final String key, label;
  final FT t;
  final List<String> opts;
  final String? ref; // record type this field points to
  final bool req;
  final String? hint;
  final String? def;
  const Fld(this.key, this.label, this.t, {this.opts = const [], this.ref, this.req = false, this.hint, this.def});
}

/// A one-tap workflow button on a record (Approve, Resolve, Check out ...): sets fields and saves.
class RecAction {
  final String label;
  final IconData icon;
  final Set<String>? roles; // null = anyone who may edit the record
  final bool Function(Rec) visible;
  final Map<String, dynamic> Function(Rec) apply;
  final String? confirm;
  const RecAction(this.label, this.icon, this.visible, this.apply, {this.roles, this.confirm});
}

/// Records of another type that point to this one (replies of a ticket, movements of an item ...), shown on the detail screen.
class ChildDef {
  final String type, refKey, label;
  const ChildDef(this.type, this.refKey, this.label);
}

typedef SpecBefore = Future<Map<String, dynamic>?> Function(Map<String, dynamic> data, Rec? existing);
typedef SpecAfter = Future<void> Function(Rec rec);

/// 0 = none, 1 = fine (green), 2 = soon (orange), 3 = overdue / expired (light red).
Color? alertTint(int level) => switch (level) { 3 => const Color(0xFFFFDADA), 2 => const Color(0xFFFFE8CC), 1 => const Color(0xFFDDF3E1), _ => null };
Color alertColor(int level) => switch (level) { 3 => const Color(0xFFE5484D), 2 => const Color(0xFFF08A24), _ => const Color(0xFF2EA66B) };

class Spec {
  final String type, title, plural;
  final IconData icon;
  final Color color;
  final List<Fld> fields;
  final String Function(Rec) titleOf;
  final String Function(Rec) subtitleOf;
  final String? statusKey; // field shown as a coloured chip
  final String? numberPrefix; // e.g. 'TKT' -> TKT-2026-001 in field `no`
  final String? dateKey; // used to sort
  final bool descending;
  final int Function(Rec)? alert; // colour coding of a row (see alertTint)
  final List<RecAction> actions;
  final List<ChildDef> children;
  final SpecBefore? beforeSave;
  final SpecAfter? afterSave;
  final int? alertRecent; // the Alerts screen only lists records of the last N days (history types)
  final String? privType; // (not used by the generated apps)
  final List<Fld> privFields;
  const Spec({
    required this.type, required this.title, required this.plural, required this.icon, required this.color, required this.fields,
    required this.titleOf, required this.subtitleOf, this.statusKey, this.numberPrefix, this.dateKey, this.descending = false,
    this.alert, this.actions = const [], this.children = const [], this.beforeSave, this.afterSave, this.alertRecent, this.privType, this.privFields = const [],
  });

  Fld? field(String k) {
    for (final f in [...fields, ...privFields]) {
      if (f.key == k) return f;
    }
    return null;
  }
}

String _s(Rec r, String k) => r.s(k);

/// 1234567.5 -> "12,34,567.50" (Indian digit grouping).
String money(num v) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(2).split('.');
  var i = parts[0];
  if (i.length > 3) {
    final last3 = i.substring(i.length - 3);
    var rest = i.substring(0, i.length - 3);
    final g = <String>[];
    while (rest.length > 2) {
      g.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) g.insert(0, rest);
    i = '${g.join(',')},$last3';
  }
  return '${neg ? '-' : ''}$i.${parts[1]}';
}

/// Colour of a status chip.
Color statusColor(String s) {
  const green = {'Active', 'Approved', 'Completed', 'Resolved', 'Closed', 'Done', 'Present', 'Received', 'Valid', 'Delivered', 'Paid', 'Available', 'Verified', 'Passed', 'Fixed'};
  const orange = {'Pending', 'Planned', 'Requested', 'Submitted', 'New', 'Open', 'In progress', 'In Progress', 'On hold', 'On Hold', 'Assigned', 'Waiting', 'Late', 'Half day', 'Draft', 'Scheduled', 'Due soon', 'Low stock'};
  const red = {'Rejected', 'Cancelled', 'Inactive', 'Absent', 'Overdue', 'Expired', 'Breached', 'Urgent', 'Failed', 'Out of stock', 'Suspended'};
  if (green.contains(s)) return const Color(0xFF2E9E5B);
  if (orange.contains(s)) return const Color(0xFFE08A00);
  if (red.contains(s)) return const Color(0xFFD64545);
  return const Color(0xFF3F7FEA);
}

double num_(Rec r, String k) => double.tryParse(r.s(k)) ?? 0;
String _joinNonEmpty(Iterable<String> a, [String sep = ' · ']) => a.where((x) => x.trim().isNotEmpty).join(sep);
int daysTo(String? date) {
  final d = parseDate(date);
  return d == null ? 99999 : d.difference(today()).inDays;
}
/// Light red when the date has passed, orange when it is within [soon] days, green otherwise (0 when there is no date).
int dateAlert(String? date, [int soon = 10]) {
  if (date == null || date.isEmpty) return 0;
  final n = daysTo(date);
  return n < 0 ? 3 : (n <= soon ? 2 : 1);
}

// ====================================================================== choices
const enqStatuses = ['New', 'Quoted', 'Booked', 'Lost'];
const quoteStatuses = ['Draft', 'Sent', 'Accepted', 'Rejected', 'Expired'];
const bookKinds = ['Flight ticket', 'Hotel', 'Tour package', 'Visa', 'Transport', 'Other'];
const bookStatuses = ['Confirmed', 'Ticketed', 'Completed', 'Cancelled'];
const supplierKinds = ['Airline', 'Hotel', 'Transport', 'Tour operator', 'Visa agent', 'Other'];
const payKinds = ['Advance', 'Part payment', 'Final payment', 'Refund'];
const modes = ['Cash', 'UPI', 'Card', 'Bank transfer', 'Cheque'];
const payableStatuses = ['Due', 'Paid'];

final specUnit = Spec(
  type: tUnit, title: 'Branch', plural: 'Branches', icon: Icons.apartment_rounded, color: const Color(0xFF8B6CF0),
  fields: const [
    Fld('name', 'Name', FT.text, req: true),
    Fld('code', 'Code', FT.text),
    Fld('address', 'Address / location', FT.multiline),
    Fld('head', 'Head / in-charge', FT.text),
  ],
  titleOf: (r) => _s(r, 'name'), subtitleOf: (r) => _joinNonEmpty([_s(r, 'code'), _s(r, 'head')]),
);

final specEnquiry = Spec(
  type: tEnquiry, title: 'Enquiry', plural: 'Enquiries and leads', icon: Icons.help_outline_rounded, color: const Color(0xFFF08A24),
  fields: [
    Fld('customer', 'Customer', FT.text, req: true),
    Fld('mobile', 'Mobile', FT.phone, req: true),
    Fld('destination', 'Destination', FT.text, req: true),
    Fld('fromDate', 'Travel from', FT.date),
    Fld('toDate', 'Travel to', FT.date),
    Fld('travellers', 'Travellers', FT.number, def: '1'),
    Fld('budget', 'Budget', FT.money),
    Fld('followUp', 'Follow-up date', FT.date),
    Fld('status', 'Status', FT.choice, opts: enqStatuses, def: 'New'),
    Fld('notes', 'Notes', FT.multiline),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('customer'), r.s('destination')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('fromDate')), r.s('travellers') + ' travellers', money(num_(r, 'budget')), r.s('status')]),
  statusKey: 'status',
  dateKey: 'followUp',
  alert: (r) => enquiryAlert(r),
  beforeSave: enquiryBefore,
  actions: [
      RecAction('Lost', Icons.thumb_down_alt_outlined, (r) => r.s('status') == 'New' || r.s('status') == 'Quoted', (r) => {'status': 'Lost'}, roles: {'org_admin', 'manager', 'consultant'}, confirm: 'Mark this enquiry as lost?', ),
    ],
  children: [ChildDef(tQuote, 'enquiryId', 'Quotations')],
);

final specQuote = Spec(
  type: tQuote, title: 'Quotation', plural: 'Quotations and itineraries', icon: Icons.request_quote_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('enquiryId', 'Enquiry', FT.ref, ref: tEnquiry, req: true),
    Fld('version', 'Version', FT.number, hint: 'Filled for you'),
    Fld('itinerary', 'Day-wise itinerary', FT.multiline),
    Fld('inclusions', 'Inclusions', FT.multiline),
    Fld('price', 'Price', FT.money, req: true),
    Fld('validUntil', 'Valid until', FT.date, req: true),
    Fld('status', 'Status', FT.choice, opts: quoteStatuses, def: 'Draft'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('enquiryName')], ' - '),
  subtitleOf: (r) => _joinNonEmpty(['v' + r.s('version'), money(num_(r, 'price')), 'valid ' + fmtDate(r.s('validUntil')), r.s('status')]),
  statusKey: 'status',
  numberPrefix: 'QTE',
  dateKey: 'validUntil',
  descending: true,
  alert: (r) => quoteAlert(r),
  beforeSave: quoteBefore,
  afterSave: quoteAfter,
  actions: [
      RecAction('Send', Icons.send_rounded, (r) => r.s('status') == 'Draft', (r) => {'status': 'Sent'}, roles: {'org_admin', 'manager', 'consultant'}, ),
      RecAction('Accepted', Icons.check_circle_outline, (r) => r.s('status') == 'Sent', (r) => {'status': 'Accepted'}, roles: {'org_admin', 'manager', 'consultant'}, confirm: 'The customer accepted this quotation?', ),
      RecAction('Rejected', Icons.thumb_down_alt_outlined, (r) => r.s('status') == 'Sent', (r) => {'status': 'Rejected'}, roles: {'org_admin', 'manager', 'consultant'}, ),
    ],
);

final specBooking = Spec(
  type: tBooking, title: 'Booking', plural: 'Bookings', icon: Icons.flight_takeoff_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('customer', 'Customer', FT.text, req: true),
    Fld('mobile', 'Mobile', FT.phone, req: true),
    Fld('kind', 'Booking type', FT.choice, opts: bookKinds, def: 'Tour package'),
    Fld('destination', 'Destination', FT.text, req: true),
    Fld('travelDate', 'Travel date', FT.date, req: true),
    Fld('returnDate', 'Return date', FT.date),
    Fld('travellers', 'Travellers', FT.number, def: '1'),
    Fld('supplierId', 'Supplier', FT.ref, ref: tSupplier),
    Fld('supplierRef', 'Supplier booking reference (PNR / voucher)', FT.text),
    Fld('sellPrice', 'Selling price', FT.money, req: true),
    Fld('cost', 'Cost (supplier)', FT.money),
    Fld('margin', 'Margin', FT.money, hint: 'Worked out for you'),
    Fld('paid', 'Received so far', FT.money, hint: 'Worked out for you'),
    Fld('balance', 'Balance', FT.money, hint: 'Worked out for you'),
    Fld('status', 'Status', FT.choice, opts: bookStatuses, def: 'Confirmed'),
    Fld('notes', 'Notes', FT.multiline),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('customer')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([r.s('kind'), r.s('destination'), fmtDate(r.s('travelDate')), r.s('status'), num_(r, 'balance') > 0.5 ? 'due ' + money(num_(r, 'balance')) : '']),
  statusKey: 'status',
  numberPrefix: 'TRV',
  dateKey: 'travelDate',
  descending: true,
  alert: (r) => bookingAlert(r),
  beforeSave: bookingBefore,
  actions: [
      RecAction('Ticketed / vouchers issued', Icons.confirmation_number_rounded, (r) => r.s('status') == 'Confirmed', (r) => {'status': 'Ticketed'}, roles: {'org_admin', 'manager', 'consultant', 'operations'}, confirm: 'Tickets / vouchers issued?', ),
      RecAction('Completed', Icons.task_alt, (r) => r.s('status') == 'Ticketed' || r.s('status') == 'Confirmed', (r) => {'status': 'Completed'}, roles: {'org_admin', 'manager', 'consultant', 'operations'}, ),
      RecAction('Cancel', Icons.cancel_outlined, (r) => r.s('status') == 'Confirmed' || r.s('status') == 'Ticketed', (r) => {'status': 'Cancelled'}, roles: {'org_admin', 'manager'}, confirm: 'Cancel this booking?', ),
    ],
  children: [ChildDef(tPayment, 'bookingId', 'Receipts'), ChildDef(tPayable, 'bookingId', 'Supplier payables'), ChildDef(tTraveller, 'bookingId', 'Travellers and documents'), ChildDef(tTour, 'bookingId', 'Tour operations')],
);

final specSupplier = Spec(
  type: tSupplier, title: 'Supplier', plural: 'Suppliers', icon: Icons.business_rounded, color: const Color(0xFF2F6AE0),
  fields: [
    Fld('name', 'Supplier', FT.text, req: true),
    Fld('kind', 'Type', FT.choice, opts: supplierKinds, def: 'Airline'),
    Fld('contact', 'Contact person', FT.text),
    Fld('phone', 'Phone', FT.phone),
    Fld('commission', 'Commission %', FT.number),
    Fld('payable', 'Payable now', FT.money, hint: 'Worked out from the payables'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('kind'), r.s('commission').isEmpty ? '' : r.s('commission') + '% commission', num_(r, 'payable') > 0 ? 'payable ' + money(num_(r, 'payable')) : '']),
  alert: (r) => num_(r, 'payable') > 0.5 ? 2 : 0,
  children: [ChildDef(tPayable, 'supplierId', 'Payables'), ChildDef(tBooking, 'supplierId', 'Bookings')],
);

final specPayment = Spec(
  type: tPayment, title: 'Receipt', plural: 'Customer receipts', icon: Icons.payments_rounded, color: const Color(0xFFE5484D),
  fields: [
    Fld('bookingId', 'Booking', FT.ref, ref: tBooking, req: true),
    Fld('kind', 'Type', FT.choice, opts: payKinds, def: 'Advance'),
    Fld('amount', 'Amount', FT.money, req: true),
    Fld('mode', 'Payment mode', FT.choice, opts: modes, def: 'UPI'),
    Fld('date', 'Date', FT.date),
    Fld('notes', 'Notes', FT.text),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('bookingName')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([r.s('kind'), money(num_(r, 'amount')), r.s('mode'), fmtDate(r.s('date'))]),
  numberPrefix: 'RCT',
  dateKey: 'date',
  descending: true,
  alert: (r) => r.s('kind') == 'Refund' ? 2 : 1,
  beforeSave: payBefore,
  afterSave: payAfter,
);

final specPayable = Spec(
  type: tPayable, title: 'Supplier payable', plural: 'Supplier payables', icon: Icons.account_balance_rounded, color: const Color(0xFFF0668F),
  fields: [
    Fld('bookingId', 'Booking', FT.ref, ref: tBooking, req: true),
    Fld('supplierId', 'Supplier', FT.ref, ref: tSupplier, req: true),
    Fld('amount', 'Amount', FT.money, hint: 'Leave empty to use the booking cost'),
    Fld('dueDate', 'Due date', FT.date, req: true),
    Fld('paidOn', 'Paid on', FT.date),
    Fld('status', 'Status', FT.choice, opts: payableStatuses, def: 'Due'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('supplierName'), r.s('bookingName')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([money(num_(r, 'amount')), 'due ' + fmtDate(r.s('dueDate')), r.s('status')]),
  statusKey: 'status',
  dateKey: 'dueDate',
  alert: (r) => r.s('status') == 'Paid' ? 1 : dateAlert(r.s('dueDate'), 7),
  beforeSave: payableBefore,
  afterSave: payableAfter,
  actions: [
      RecAction('Pay', Icons.paid_rounded, (r) => r.s('status') == 'Due', (r) => {'status': 'Paid', 'paidOn': dateStr(today())}, roles: {'org_admin', 'manager', 'accounts'}, confirm: 'Record this payment to the supplier as made today?', ),
    ],
);

final specTraveller = Spec(
  type: tTraveller, title: 'Traveller', plural: 'Travellers and documents', icon: Icons.badge_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('bookingId', 'Booking', FT.ref, ref: tBooking, req: true),
    Fld('name', 'Name (as on passport)', FT.text, req: true),
    Fld('passportNo', 'Passport number', FT.text),
    Fld('passportExpiry', 'Passport expiry', FT.date),
    Fld('visaNo', 'Visa number', FT.text),
    Fld('visaExpiry', 'Visa expiry', FT.date),
    Fld('ticketNo', 'Ticket / voucher no', FT.text),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('bookingName'), r.s('passportNo').isEmpty ? '' : 'passport ' + r.s('passportNo'), r.s('passportExpiry').isEmpty ? '' : 'expires ' + fmtDate(r.s('passportExpiry'))]),
  dateKey: 'passportExpiry',
  alert: (r) => travellerAlert(r),
  beforeSave: travellerBefore,
);

final specTour = Spec(
  type: tTour, title: 'Tour operation', plural: 'Tour operations', icon: Icons.tour_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('bookingId', 'Booking', FT.ref, ref: tBooking, req: true),
    Fld('guide', 'Guide', FT.text),
    Fld('vehicle', 'Vehicle', FT.text),
    Fld('dailyPlan', 'Daily plan', FT.multiline),
    Fld('rating', 'Feedback rating (1-5)', FT.number),
    Fld('feedback', 'Customer feedback', FT.multiline),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('bookingName'),
  subtitleOf: (r) => _joinNonEmpty([r.s('guide'), r.s('vehicle'), r.s('rating').isEmpty ? '' : r.s('rating') + ' / 5']),
  alert: (r) => 0,
  beforeSave: tourBefore,
);

final Map<String, Spec> specs = {
  tUnit: specUnit,
  tEnquiry: specEnquiry,
  tQuote: specQuote,
  tBooking: specBooking,
  tSupplier: specSupplier,
  tPayment: specPayment,
  tPayable: specPayable,
  tTraveller: specTraveller,
  tTour: specTour,
};

/// Choices a person may pick (approvals can only be given by the right roles; the spreadsheet script refuses them from anyone else).
List<String> domainOptions(Spec spec, Fld f, Map<String, dynamic> v) {
  if (spec.type == tPayment && f.key == 'kind' && !Perms.hasAny({'org_admin', 'manager'})) return [for (final o in f.opts) if (o != 'Refund') o];
  return f.opts;
}

/// Called when a field changes in a form (dependent choices).
void domainOnChange(Spec spec, String key, Map<String, dynamic> v) {
}


// ====================================================================== travel agency rules
void _say(String m) {
  final c = navKey.currentContext;
  if (c != null) toast(c, m);
}

double _n(dynamic v) => double.tryParse('${v ?? ''}') ?? 0;

int enquiryAlert(Rec r) {
  final s = r.s('status');
  if (s == 'Booked' || s == 'Lost') return 0;
  return r.s('followUp').isEmpty ? 1 : dateAlert(r.s('followUp'), 3);
}

/// Sent quotation: light red once the validity is over, orange within 3 days.
int quoteAlert(Rec r) {
  final s = r.s('status');
  if (s == 'Accepted') return 1;
  if (s == 'Rejected' || s == 'Expired') return 0;
  return dateAlert(r.s('validUntil'), 3);
}

/// Unpaid balance: light red once the travel date is near or passed, orange within 15 days.
int bookingAlert(Rec r) {
  final s = r.s('status');
  if (s == 'Cancelled') return 0;
  final bal = num_(r, 'balance');
  if (r.s('travelDate').isEmpty) return 1;
  final d = daysTo(r.s('travelDate'));
  if (bal > 0.5 && d <= 3) return 3;
  if (bal > 0.5 && d <= 15) return 2;
  if (s == 'Confirmed' && d <= 7 && d >= 0) return 2;
  return 1;
}

/// Passport valid for 6 months after travel, visa valid for the travel dates.
int travellerAlert(Rec r) {
  final pe = r.s('passportExpiry'), ve = r.s('visaExpiry'), td = r.s('travelDate');
  if (td.isEmpty) return pe.isEmpty ? 1 : dateAlert(pe, 30);
  final t = DateTime.tryParse(td);
  if (t == null) return 1;
  if (pe.isNotEmpty && DateTime.tryParse(pe) != null && DateTime.parse(pe).difference(t).inDays < 180) return 3;
  if (ve.isNotEmpty && ve.compareTo(td) < 0) return 3;
  if (ve.isNotEmpty && DateTime.tryParse(ve) != null && DateTime.parse(ve).difference(t).inDays < 15) return 2;
  return 1;
}

Future<Map<String, dynamic>?> enquiryBefore(Map<String, dynamic> data, Rec? existing) async {
  data['mobile'] = normMobile('${data['mobile'] ?? ''}');
  final a = '${data['fromDate'] ?? ''}', b = '${data['toDate'] ?? ''}';
  if (a.isNotEmpty && b.isNotEmpty && b.compareTo(a) < 0) {
    _say('Travel end date is before the start date.');
    return null;
  }
  return data;
}

Future<Map<String, dynamic>?> quoteBefore(Map<String, dynamic> data, Rec? existing) async {
  final e = await Store.get('${data['enquiryId'] ?? ''}');
  if (e == null) {
    _say('Choose the enquiry.');
    return null;
  }
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = e.s('unitId');
  if (_n(data['price']) <= 0) {
    _say('Enter the price.');
    return null;
  }
  if (existing == null) {
    final n = (await Store.list(tQuote)).where((q) => q.s('enquiryId') == e.id).length;
    data['version'] = n + 1;
  }
  if ('${data['status']}' == 'Sent' || '${data['status']}' == 'Accepted') {
    if ('${data['validUntil'] ?? ''}'.compareTo(dateStr(today())) < 0 && '${data['status']}' == 'Sent') {
      _say('The validity date has already passed.');
      return null;
    }
  }
  return data;
}

/// A sent quotation moves the enquiry to Quoted; an accepted one marks it Booked.
Future<void> quoteAfter(Rec r) async {
  final e = await Store.get(r.s('enquiryId'));
  if (e == null) return;
  String? st;
  if (r.s('status') == 'Sent' && e.s('status') == 'New') st = 'Quoted';
  if (r.s('status') == 'Accepted' && e.s('status') != 'Booked') st = 'Booked';
  if (st != null) await Store.save(tEnquiry, id: e.id, data: {...e.data, 'status': st}, audit: false);
}

Future<Map<String, dynamic>> _totals(Map<String, dynamic> d, String? id) async {
  var paid = 0.0;
  if (id != null) {
    for (final p in await Store.list(tPayment)) {
      if (p.s('bookingId') != id) continue;
      paid += p.s('kind') == 'Refund' ? -num_(p, 'amount') : num_(p, 'amount');
    }
  }
  final sell = _n(d['sellPrice']);
  return {'margin': double.parse((sell - _n(d['cost'])).toStringAsFixed(2)), 'paid': paid, 'balance': double.parse((sell - paid).toStringAsFixed(2))};
}

Future<Map<String, dynamic>?> bookingBefore(Map<String, dynamic> data, Rec? existing) async {
  data['mobile'] = normMobile('${data['mobile'] ?? ''}');
  final sp = await Store.get('${data['supplierId'] ?? ''}');
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = sp?.s('unitId') ?? '';
  final a = '${data['travelDate'] ?? ''}', b = '${data['returnDate'] ?? ''}';
  if (b.isNotEmpty && b.compareTo(a) < 0) {
    _say('Return date is before the travel date.');
    return null;
  }
  if (_n(data['sellPrice']) <= 0) {
    _say('Enter the selling price.');
    return null;
  }
  if (_n(data['cost']) > _n(data['sellPrice'])) {
    _say('Cost is more than the selling price. Check the amounts.');
    return null;
  }
  data.addAll(await _totals(data, existing?.id));
  return data;
}

Future<void> _refresh(String id) async {
  final b = await Store.get(id);
  if (b == null) return;
  final f = await _totals(b.data, b.id);
  if (f['paid'] != _n(b.s('paid')) || f['balance'] != _n(b.s('balance')) || f['margin'] != _n(b.s('margin'))) await Store.save(tBooking, id: b.id, data: {...b.data, ...f}, audit: false);
}

Future<Map<String, dynamic>?> _bookingOf(Map<String, dynamic> data) async {
  final b = await Store.get('${data['bookingId'] ?? ''}');
  if (b == null) {
    _say('Choose the booking.');
    return null;
  }
  data['customer'] = b.s('customer');
  data['travelDate'] = b.s('travelDate');
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = b.s('unitId');
  return data;
}

Future<Map<String, dynamic>?> payBefore(Map<String, dynamic> data, Rec? existing) async {
  if (await _bookingOf(data) == null) return null;
  final b = await Store.get('${data['bookingId']}');
  if (b!.s('status') == 'Cancelled' && '${data['kind']}' != 'Refund') {
    _say('This booking is cancelled. Only a refund can be recorded.');
    return null;
  }
  if (_n(data['amount']) <= 0) {
    _say('Enter the amount.');
    return null;
  }
  if ('${data['kind']}' != 'Refund' && _n(data['amount']) > num_(b, 'balance') + 0.5 && existing == null) {
    _say('This is more than the balance of ${money(num_(b, 'balance'))}.');
    return null;
  }
  if ('${data['date'] ?? ''}'.isEmpty) data['date'] = dateStr(today());
  return data;
}

Future<void> payAfter(Rec r) async => _refresh(r.s('bookingId'));

Future<Map<String, dynamic>?> payableBefore(Map<String, dynamic> data, Rec? existing) async {
  if (await _bookingOf(data) == null) return null;
  final b = await Store.get('${data['bookingId']}');
  if (_n(data['amount']) <= 0) data['amount'] = _n(b!.s('cost'));
  if (_n(data['amount']) <= 0) {
    _say('Enter the amount (the booking has no cost).');
    return null;
  }
  if ('${data['status']}' == 'Paid' && '${data['paidOn'] ?? ''}'.isEmpty) data['paidOn'] = dateStr(today());
  return data;
}

Future<void> payableAfter(Rec r) async {
  final sp = await Store.get(r.s('supplierId'));
  if (sp == null) return;
  var due = 0.0;
  for (final p in await Store.list(tPayable)) {
    if (p.s('supplierId') == sp.id && p.s('status') == 'Due') due += num_(p, 'amount');
  }
  if (_n(sp.s('payable')) != due) await Store.save(tSupplier, id: sp.id, data: {...sp.data, 'payable': due}, audit: false);
}

Future<Map<String, dynamic>?> travellerBefore(Map<String, dynamic> data, Rec? existing) async {
  if (await _bookingOf(data) == null) return null;
  final b = await Store.get('${data['bookingId']}');
  final pe = '${data['passportExpiry'] ?? ''}', td = b!.s('travelDate');
  if (pe.isNotEmpty && td.isNotEmpty && pe.compareTo(td) < 0) {
    _say('The passport expires before the travel date.');
    return null;
  }
  return data;
}

Future<Map<String, dynamic>?> tourBefore(Map<String, dynamic> data, Rec? existing) async {
  if (await _bookingOf(data) == null) return null;
  final rt = int.tryParse('${data['rating'] ?? ''}');
  if ('${data['rating'] ?? ''}'.isNotEmpty && (rt == null || rt < 1 || rt > 5)) {
    _say('Rating must be from 1 to 5.');
    return null;
  }
  return data;
}
