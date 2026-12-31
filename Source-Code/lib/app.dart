import 'package:material_ui/material_ui.dart';

import 'models/customer.dart';
import 'models/discount_slab.dart';
import 'models/product.dart';
import 'models/quotation.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/products_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quotation_generator_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/database_service.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _showOnboarding = true;
  bool _isAuthenticated = false;
  bool _showRegister = false;
  final List<Product> _products = [];
  final List<DiscountSlab> _discountSlabs = [];
  final List<Customer> _customers = [];
  final List<Quotation> _quotations = [];

  @override
  void initState() {
    super.initState();
    _loadPersistedData();
  }

  Future<void> _loadPersistedData() async {
    try {
      final db = DatabaseService.instance;
      final products = await db.getProducts();
      final slabs = await db.getDiscountSlabs();
      final customers = await db.getCustomers();
      final quotations = await db.getQuotations();
      if (!mounted) return;
      setState(() {
        _products
          ..clear()
          ..addAll(products);
        _discountSlabs
          ..clear()
          ..addAll(slabs);
        _customers
          ..clear()
          ..addAll(customers);
        _quotations
          ..clear()
          ..addAll(quotations);
      });
    } catch (_) {
      // Keep lists empty if SQLite is unavailable (e.g., widget tests).
    }
  }

  void _addProduct(Product product) {
    setState(() => _products.add(product));
    DatabaseService.instance.insertProduct(product).ignore();
  }

  void _updateProduct(Product updated) {
    setState(() {
      final index = _products.indexWhere((p) => p.id == updated.id);
      if (index != -1) {
        _products[index] = updated;
      }
    });
    DatabaseService.instance.updateProduct(updated).ignore();
  }

  void _deleteProduct(String id) {
    setState(() => _products.removeWhere((p) => p.id == id));
    DatabaseService.instance.deleteProduct(id).ignore();
  }

  void _addQuotation(Quotation quotation) {
    setState(() => _quotations.insert(0, quotation));
    DatabaseService.instance.insertQuotation(quotation).ignore();
  }

  void _deleteQuotation(String id) {
    setState(() => _quotations.removeWhere((q) => q.id == id));
    DatabaseService.instance.deleteQuotation(id).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        productCount: _products.length,
        quotationCount: _quotations.length,
        onCalculate: () => setState(() => _selectedIndex = 2),
        onGuide: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GuideScreen(
              onCalculate: () => setState(() => _selectedIndex = 2),
            ),
          ),
        ),
      ),
      ProductsScreen(
        products: _products,
        onAddProduct: _addProduct,
        onUpdateProduct: _updateProduct,
        onDeleteProduct: _deleteProduct,
      ),
      QuotationGeneratorScreen(
        products: _products,
        discountSlabs: _discountSlabs,
        onCreateQuotation: _addQuotation,
      ),
      HistoryScreen(
        quotations: _quotations,
        onDeleteQuotation: _deleteQuotation,
        onCalculate: () => setState(() => _selectedIndex = 2),
      ),
      ProfileScreen(
        onSignOut: () => setState(() {
          _isAuthenticated = false;
          _showRegister = false;
          _selectedIndex = 0;
        }),
      ),
    ];

    final mainScaffold = Scaffold(
      key: const ValueKey('main_scaffold'),
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.note_add_outlined),
            selectedIcon: Icon(Icons.note_add),
            label: 'Create Quote',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );

    return MaterialApp(
      title: 'Transitio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash_screen'),
                onFinished: () => setState(() => _showSplash = false),
              )
            : _showOnboarding
                ? OnboardingScreen(
                    key: const ValueKey('onboarding_screen'),
                    onCompleted: () => setState(() => _showOnboarding = false),
                  )
                : !_isAuthenticated
                    ? _showRegister
                        ? RegisterScreen(
                            key: const ValueKey('register_screen'),
                            onRegisterSuccess: () =>
                                setState(() => _isAuthenticated = true),
                            onBackToLogin: () =>
                                setState(() => _showRegister = false),
                          )
                        : LoginScreen(
                            key: const ValueKey('login_screen'),
                            onLoginSuccess: () =>
                                setState(() => _isAuthenticated = true),
                            onCreateAccount: () =>
                                setState(() => _showRegister = true),
                          )
                    : mainScaffold,
      ),
    );
  }
}
