import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../repositories/mock_order_repository.dart';
import '../repositories/firestore_product_repository.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/order_view_model.dart';
import '../viewmodels/product_view_model.dart';
import 'account_screen.dart';
import 'admin_order_screen.dart';
import 'admin_product_screen.dart';
import 'cart_screen.dart';
import 'category_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'order_screen.dart';
import 'product_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({
    required this.user,
    required this.authViewModel,
    required this.onLogout,
    super.key,
  });

  final AppUser user;
  final AuthViewModel authViewModel;
  final VoidCallback onLogout;

  @override
  State<MainLayout> createState() {
    return _MainLayoutState();
  }
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  late AppUser _currentUser;

  late final ProductViewModel _productViewModel;
  late final CartViewModel _cartViewModel;
  late final OrderViewModel _orderViewModel;

  static const List<String> _titles = [
    'Trang chủ',
    'Danh mục',
    'Giỏ hàng',
    'Đơn hàng',
    'Tài khoản',
  ];

  @override
  void initState() {
    super.initState();

    _currentUser = widget.user;

    _productViewModel = ProductViewModel(
      FirestoreProductRepository(),
    );

    _cartViewModel = CartViewModel();

    _orderViewModel = OrderViewModel(
      MockOrderRepository(),
    );

    _productViewModel.loadProducts();
  }

  @override
  void didUpdateWidget(covariant MainLayout oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.user.id == widget.user.id &&
        oldWidget.user != widget.user) {
      _currentUser = widget.user;
    }
  }

  List<Widget> _buildPages() {
    return [
      ProductScreen(
        productViewModel: _productViewModel,
        cartViewModel: _cartViewModel,
      ),

      CategoryScreen(
        productViewModel: _productViewModel,
        onCategorySelected: _openSelectedCategory,
      ),

      CartScreen(
        viewModel: _cartViewModel,
        orderViewModel: _orderViewModel,
        userId: _currentUser.id,
      ),

      OrderScreen(
        viewModel: _orderViewModel,
        userId: _currentUser.id,
      ),

      AccountScreen(
        user: _currentUser,
        onLogout: widget.onLogout,
        onEditProfile: _openEditProfile,
        onChangePassword: _openChangePassword,
        onOpenProductManagement: _currentUser.isAdmin
            ? _openProductManagement
            : null,
        onOpenOrderManagement: _currentUser.isAdmin
            ? _openOrderManagement
            : null,
      ),
    ];
  }

  void _openSelectedCategory(String category) {
    setState(() {
      _selectedIndex = 0;
    });
  }

  Future<void> _openEditProfile() async {
    widget.authViewModel.clearError();

    final AppUser? editedUser =
    await Navigator.of(context).push<AppUser>(
      MaterialPageRoute(
        builder: (context) {
          return EditProfileScreen(
            user: _currentUser,
          );
        },
      ),
    );

    if (!mounted || editedUser == null) {
      return;
    }

    final bool success =
    await widget.authViewModel.updateProfile(
      user: editedUser,
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.authViewModel.errorMessage ??
                'Không thể cập nhật thông tin cá nhân',
          ),
        ),
      );

      return;
    }

    final AppUser? savedUser =
        widget.authViewModel.currentUser;

    if (savedUser != null) {
      setState(() {
        _currentUser = savedUser;
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Đã lưu thông tin cá nhân',
        ),
      ),
    );
  }

  Future<void> _openChangePassword() async {
    widget.authViewModel.clearError();

    final bool? changed =
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) {
          return ChangePasswordScreen(
            viewModel: widget.authViewModel,
          );
        },
      ),
    );

    if (!mounted || changed != true) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Mật khẩu đã được thay đổi',
        ),
      ),
    );
  }

  void _openProductManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return AdminProductScreen(
            viewModel: _productViewModel,
          );
        },
      ),
    );
  }

  void _openOrderManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return AdminOrderScreen(
            viewModel: _orderViewModel,
          );
        },
      ),
    );
  }

  void _changePage(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 3) {
      _orderViewModel.loadOrders(
        userId: _currentUser.id,
      );
    }
  }

  @override
  void dispose() {
    _productViewModel.dispose();
    _cartViewModel.dispose();
    _orderViewModel.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = _buildPages();

    return AnimatedBuilder(
      animation: _cartViewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _titles[_selectedIndex],
            ),
            centerTitle: true,
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _changePage,
            destinations: [
              const NavigationDestination(
                icon: Icon(
                  Icons.home_outlined,
                ),
                selectedIcon: Icon(
                  Icons.home,
                ),
                label: 'Trang chủ',
              ),
              const NavigationDestination(
                icon: Icon(
                  Icons.category_outlined,
                ),
                selectedIcon: Icon(
                  Icons.category,
                ),
                label: 'Danh mục',
              ),
              NavigationDestination(
                icon: _CartIcon(
                  quantity: _cartViewModel.totalQuantity,
                  selected: false,
                ),
                selectedIcon: _CartIcon(
                  quantity: _cartViewModel.totalQuantity,
                  selected: true,
                ),
                label: 'Giỏ hàng',
              ),
              const NavigationDestination(
                icon: Icon(
                  Icons.receipt_long_outlined,
                ),
                selectedIcon: Icon(
                  Icons.receipt_long,
                ),
                label: 'Đơn hàng',
              ),
              const NavigationDestination(
                icon: Icon(
                  Icons.person_outline,
                ),
                selectedIcon: Icon(
                  Icons.person,
                ),
                label: 'Tài khoản',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CartIcon extends StatelessWidget {
  const _CartIcon({
    required this.quantity,
    required this.selected,
  });

  final int quantity;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          selected
              ? Icons.shopping_cart
              : Icons.shopping_cart_outlined,
        ),
        if (quantity > 0)
          Positioned(
            top: -8,
            right: -10,
            child: Container(
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                quantity > 99 ? '99+' : '$quantity',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}