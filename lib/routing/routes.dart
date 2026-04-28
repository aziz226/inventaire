/// Route path constants used by [go_router].
class Routes {
  Routes._();

  static const dashboard = '/dashboard';
  static const products = '/products';
  static const categories = '/categories';
  static const brands = '/brands';
  static const sales = '/sales';
  static const purchases = '/purchases';
  static const customers = '/customers';
  static const suppliers = '/suppliers';
  static const invoices = '/invoices';
  static const reports = '/reports';
  static const settings = '/settings';

  // Comptabilité
  static const accounting = '/accounting';
  static const expenses = '/accounting/expenses';
  static const savings = '/accounting/savings';

  // Auth (separate shell)
  static const login = '/auth/login';
  static const signup = '/auth/signup';
  static const forgotPassword = '/auth/forgot';
  static const otp = '/auth/otp';
}
