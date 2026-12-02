import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/perms.dart';
import '../core/store.dart';
import '../core/util.dart';
import '../ui.dart';
import 'forms.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'users_screen.dart';
import 'backup_screen.dart';


/// One module of the app (a tile on the phone dashboard, an entry in the Windows sidebar).
class Module {
  final IconData icon;
  final String label;
  final Color color;
  final bool Function() visible;
  final Widget Function() build;
  final bool badge; // pending-approval badge
  const Module(this.icon, this.label, this.color, this.visible, this.build, {this.badge = false});
}

List<Module> allModules() => [
      Module(Icons.help_outline_rounded, 'Enquiries and leads', const Color(0xFFF08A24), () => Perms.canRead(tEnquiry), () => EntityListScreen(spec: specEnquiry, prefill: {'status': 'New'})),
      Module(Icons.request_quote_rounded, 'Quotations', const Color(0xFF8B6CF0), () => Perms.canRead(tQuote), () => EntityListScreen(spec: specQuote, prefill: {'status': 'Draft'})),
      Module(Icons.flight_takeoff_rounded, 'Bookings', const Color(0xFF2EA66B), () => Perms.canRead(tBooking), () => EntityListScreen(spec: specBooking, prefill: {'status': 'Confirmed'})),
      Module(Icons.badge_rounded, 'Travellers and documents', const Color(0xFF8B6CF0), () => Perms.canRead(tTraveller), () => EntityListScreen(spec: specTraveller)),
      Module(Icons.business_rounded, 'Suppliers', const Color(0xFF2F6AE0), () => Perms.canRead(tSupplier), () => EntityListScreen(spec: specSupplier)),
      Module(Icons.payments_rounded, 'Customer receipts', const Color(0xFFE5484D), () => Perms.canRead(tPayment), () => EntityListScreen(spec: specPayment, prefill: {'date': dateStr(today())})),
      Module(Icons.account_balance_rounded, 'Supplier payables', const Color(0xFFF0668F), () => Perms.canRead(tPayable), () => EntityListScreen(spec: specPayable, prefill: {'status': 'Due'})),
      Module(Icons.tour_rounded, 'Tour operations', const Color(0xFF2EA66B), () => Perms.canRead(tTour), () => EntityListScreen(spec: specTour)),

      Module(Icons.apartment_rounded, 'Branches', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tEnquiry)) (Icons.help_outline_rounded, 'New enquiry', const Color(0xFFF08A24), () => EntityEditScreen(spec: specEnquiry, prefill: {'status': 'New'})),
      if (Perms.canWrite(tQuote)) (Icons.request_quote_rounded, 'New quotation', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specQuote, prefill: {'status': 'Draft'})),
      if (Perms.canWrite(tBooking)) (Icons.flight_takeoff_rounded, 'New booking', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specBooking, prefill: {'status': 'Confirmed'})),
      if (Perms.canWrite(tPayment)) (Icons.payments_rounded, 'Take a payment', const Color(0xFFE5484D), () => EntityEditScreen(spec: specPayment, prefill: {'date': dateStr(today())})),

    ];
