import 'package:flutter/material.dart';
import 'package:ospera_app/screens/splash_screen.dart';
import 'package:ospera_app/screens/role_selection_screen.dart';
import 'package:ospera_app/screens/signup_screen.dart';
import 'package:ospera_app/screens/login_screen.dart';
import 'package:ospera_app/screens/dashboard_screen.dart';
import 'package:ospera_app/screens/admin_dashboard_screen.dart';
import 'package:ospera_app/screens/admin_pending_requests.dart';
import 'package:ospera_app/screens/admin_supplier_list.dart';
import 'package:ospera_app/screens/admin_investor_list.dart';
import 'package:ospera_app/screens/admin_consumer_list.dart';
import 'package:ospera_app/screens/admin_kyc_details.dart';
import 'package:ospera_app/screens/admin_supplier_details.dart';
import 'package:ospera_app/screens/supplier_dashboard.dart';
import 'package:ospera_app/screens/consumer_dashboard.dart';
import 'package:ospera_app/screens/investor_dashboard.dart';
import 'package:ospera_app/screens/credit_request_screen.dart';
import 'package:ospera_app/screens/admin_credit_requests_screen.dart';
import 'package:ospera_app/screens/credit_transactions_screen.dart';
import 'package:ospera_app/screens/product_list_screen.dart';
import 'package:ospera_app/screens/send_rfq_screen.dart';
import 'package:ospera_app/screens/consumer_orders_screen.dart';
import 'package:ospera_app/screens/admin_rfq_workflow_screen.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case '/roles':
        return MaterialPageRoute(builder: (_) => RoleSelectionScreen());
      case '/signup':
        return MaterialPageRoute(
          builder: (_) => SignupScreen(role: args as String),
        );
      case '/login':
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => DashboardScreen(role: args as Map<String, dynamic>),
        );
      case '/admin':
        return MaterialPageRoute(builder: (_) => AdminDashboardScreen());
      case '/admin/pending-requests':
        return MaterialPageRoute(builder: (_) => AdminPendingRequests());
      case '/admin/suppliers':
        return MaterialPageRoute(builder: (_) => AdminSupplierList());
      case '/admin/supplier-details':
        return MaterialPageRoute(
          builder: (_) =>
              AdminSupplierDetails(supplierData: args as Map<String, dynamic>),
        );
      case '/admin/investors':
        return MaterialPageRoute(builder: (_) => AdminInvestorList());
      case '/admin/consumers':
        return MaterialPageRoute(builder: (_) => AdminConsumerList());
      case '/admin/kyc-details':
        return MaterialPageRoute(
          builder: (_) =>
              AdminKYCDetails(userData: args as Map<String, dynamic>),
        );
      case '/supplier':
        return MaterialPageRoute(
          builder: (_) =>
              SupplierDashboard(userData: args as Map<String, dynamic>),
        );
      case '/consumer':
        return MaterialPageRoute(
          builder: (_) =>
              ConsumerDashboard(userData: args as Map<String, dynamic>),
        );
      case '/investor':
        return MaterialPageRoute(
          builder: (_) =>
              InvestorDashboard(userData: args as Map<String, dynamic>),
        );
      case '/credit-request':
        return MaterialPageRoute(builder: (_) => CreditRequestScreen());
      case '/credit-transactions':
        return MaterialPageRoute(builder: (_) => CreditTransactionsScreen());
      case '/admin/credit-requests':
        return MaterialPageRoute(builder: (_) => AdminCreditRequestsScreen());
      case '/product-list':
        return MaterialPageRoute(builder: (_) => const ProductListScreen());
      case '/send-rfq':
        return MaterialPageRoute(builder: (_) => const SendRFQScreen());
      case '/ongoing-deals':
        return MaterialPageRoute(builder: (_) => const ConsumerOrdersScreen());
      case '/admin/rfq-workflow':
        return MaterialPageRoute(
          builder: (_) => const AdminRFQWorkflowScreen(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(body: Center(child: Text('No route'))),
        );
    }
  }
}
