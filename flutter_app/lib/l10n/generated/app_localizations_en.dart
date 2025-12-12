// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mini Ecommerce';

  @override
  String get home => 'Home';

  @override
  String get categories => 'Categories';

  @override
  String get cart => 'Cart';

  @override
  String get wishlist => 'Wishlist';

  @override
  String get profile => 'Profile';

  @override
  String get search => 'Search';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get searchHint => 'Search for products';

  @override
  String get brands => 'Brands';

  @override
  String get popularProducts => 'Popular Products';

  @override
  String get seeAll => 'See All';

  @override
  String get noProductsAvailable => 'No products available';

  @override
  String get summerSale => 'Summer Sale';

  @override
  String get upTo40Off => 'Up to 40% Off';

  @override
  String get newArrivals => 'New Arrivals';

  @override
  String get checkOutLatest => 'Check out the latest';

  @override
  String get freeShipping => 'Free Shipping';

  @override
  String get onOrdersOver50 => 'On orders over \$50';

  @override
  String get shopNow => 'Shop Now';

  @override
  String get electronics => 'Electronics';

  @override
  String get fashion => 'Fashion';

  @override
  String get homeCategory => 'Home';

  @override
  String get beauty => 'Beauty';

  @override
  String get sports => 'Sports';

  @override
  String get books => 'Books';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get viewCart => 'View Cart';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get inStock => 'In Stock';

  @override
  String onlyLeftInStock(int count) {
    return 'Only $count left';
  }

  @override
  String get lowStock => 'Low Stock';

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String qtyLabel(int count) {
    return 'Qty: $count';
  }

  @override
  String get total => 'Total';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get tax => 'Tax';

  @override
  String taxAmount(String rate) {
    return 'Tax ($rate%)';
  }

  @override
  String get shipping => 'Shipping';

  @override
  String get free => 'Free';

  @override
  String get each => 'each';

  @override
  String get discount => 'Discount';

  @override
  String get enterCouponCode => 'Enter coupon code';

  @override
  String get apply => 'Apply';

  @override
  String couponAppliedSavings(String amount) {
    return 'Coupon applied! You save \$$amount';
  }

  @override
  String get pleaseEnterCouponCode => 'Please enter a coupon code';

  @override
  String get invalidCouponCode => 'Invalid coupon code';

  @override
  String get emptyCart => 'Your cart is empty';

  @override
  String get emptyCartDescription =>
      'Add some products to your cart to see them here';

  @override
  String get startShopping => 'Start Shopping';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get clearCartConfirm => 'Are you sure you want to clear your cart?';

  @override
  String get checkout => 'Checkout';

  @override
  String get proceedToCheckout => 'Proceed to Checkout';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get orderPlaced => 'Order Placed!';

  @override
  String orderPlacedSuccess(int id) {
    return 'Order #$id placed successfully!';
  }

  @override
  String get shippingAddress => 'Shipping Address';

  @override
  String get enterShippingDetails => 'Enter your shipping details';

  @override
  String get fullName => 'Full Name';

  @override
  String get streetAddress => 'Street Address';

  @override
  String get city => 'City';

  @override
  String get zipCode => 'ZIP Code';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get selectPaymentMethod => 'Select your preferred payment method';

  @override
  String get creditDebitCard => 'Credit/Debit Card';

  @override
  String get visaMastercard => 'Visa, Mastercard, Amex';

  @override
  String get paypal => 'PayPal';

  @override
  String get payWithPaypal => 'Pay with your PayPal account';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get payWhenReceive => 'Pay when you receive';

  @override
  String get cardDetails => 'Card Details';

  @override
  String get demoMode => 'Demo mode - no real payment processing';

  @override
  String get orderReview => 'Order Review';

  @override
  String get reviewOrderBefore => 'Please review your order before placing';

  @override
  String orderItems(int count) {
    return 'Order Items ($count)';
  }

  @override
  String get continueBtn => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get myOrders => 'My Orders';

  @override
  String get noOrdersYet => 'No Orders Yet';

  @override
  String get orderHistoryAppearHere =>
      'Your order history will appear here once you make your first purchase.';

  @override
  String get order => 'Order';

  @override
  String orderNumber(int id) {
    return 'Order #$id';
  }

  @override
  String items(int count) {
    return '$count item(s)';
  }

  @override
  String get customer => 'Customer';

  @override
  String get user => 'User';

  @override
  String get unknown => 'Unknown';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get pending => 'Pending';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get delivered => 'Delivered';

  @override
  String get shipped => 'Shipped';

  @override
  String get emptyWishlist => 'Your wishlist is empty';

  @override
  String get emptyWishlistDescription =>
      'Save items you like by tapping the heart icon on any product.';

  @override
  String get browseProducts => 'Browse Products';

  @override
  String get clearWishlist => 'Clear Wishlist';

  @override
  String get clearWishlistConfirm =>
      'Are you sure you want to remove all items from your wishlist?';

  @override
  String get addedToWishlist => 'Added to wishlist';

  @override
  String get removedFromWishlist => 'Removed from wishlist';

  @override
  String get saveYourFavorites => 'Save Your Favorites';

  @override
  String get signInToSaveItems =>
      'Sign in to save items you love and access them anytime.';

  @override
  String get clearAll => 'Clear All';

  @override
  String wishlistCount(int count) {
    return 'Wishlist ($count)';
  }

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get signUpToGetStarted => 'Sign up to get started';

  @override
  String get createAccount => 'Create Account';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get browseAsGuest => 'Browse as Guest';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get welcome => 'Welcome to Mini Ecommerce';

  @override
  String get signInDescription =>
      'Sign in to track orders, save favorites, and more.';

  @override
  String get welcomeMessage => 'Welcome! Your account has been created.';

  @override
  String get accountCreated => 'Account created! Please sign in.';

  @override
  String get settings => 'Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get notifications => 'Notifications';

  @override
  String get manageNotifications => 'Manage notification settings';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get shopping => 'Shopping';

  @override
  String get trackManageOrders => 'Track and manage your orders';

  @override
  String get savedItems => 'Your saved items';

  @override
  String get addresses => 'Addresses';

  @override
  String get manageAddresses => 'Manage delivery addresses';

  @override
  String get admin => 'Admin';

  @override
  String get adminPanel => 'Admin Panel';

  @override
  String get manageProductsOrders => 'Manage products and orders';

  @override
  String get addProduct => 'Add Product';

  @override
  String get allOrders => 'All Orders';

  @override
  String get lowStockAlerts => 'Low Stock';

  @override
  String get productName => 'Product Name';

  @override
  String get description => 'Description';

  @override
  String get stock => 'Stock';

  @override
  String get imageUrl => 'Image URL';

  @override
  String productAdded(String name) {
    return 'Product \"$name\" added successfully!';
  }

  @override
  String get allProductsWellStocked => 'All products are well stocked!';

  @override
  String get noOrdersYetAdmin => 'No orders yet';

  @override
  String get support => 'Support';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get getHelp => 'Get help with your account';

  @override
  String get termsConditions => 'Terms & Conditions';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get version => 'Version';

  @override
  String get comingSoon => 'Coming soon!';

  @override
  String get notificationsComingSoon => 'Notifications coming soon!';

  @override
  String get addressesComingSoon => 'Addresses coming soon!';

  @override
  String get languageComingSoon => 'Language settings coming soon!';

  @override
  String get helpComingSoon => 'Help center coming soon!';

  @override
  String get editProfileComingSoon => 'Edit profile coming soon!';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get clear => 'Clear';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get info => 'Info';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get productDetails => 'Product Details';

  @override
  String reviews(int count) {
    return '$count reviews';
  }

  @override
  String get readMore => 'Read more';

  @override
  String get showLess => 'Show less';

  @override
  String get noDescription => 'No description available.';

  @override
  String get off20 => '20% OFF';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get goHome => 'Go Home';

  @override
  String get goBack => 'Go Back';

  @override
  String get productNotFound => 'Product not found';

  @override
  String get filters => 'Filters';

  @override
  String get reset => 'Reset';

  @override
  String get priceRange => 'Price Range';

  @override
  String get inStockOnly => 'In Stock Only';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get tryAdjustingFilters => 'Try adjusting your filters or search term';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get checkBackLater => 'Check back later for new products';

  @override
  String productsCount(int count) {
    return '$count products';
  }

  @override
  String stockLeft(int stock) {
    return '$stock left';
  }

  @override
  String get required => 'Required';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get pleaseEnterAddress => 'Please enter your address';

  @override
  String get pleaseEnterPhone => 'Please enter your phone number';

  @override
  String get pleaseEnterProductName => 'Please enter product name';

  @override
  String get pleaseEnterPrice => 'Please enter price';

  @override
  String get pleaseEnterValidPrice => 'Please enter a valid price';

  @override
  String get pleaseEnterStock => 'Please enter stock quantity';

  @override
  String get pleaseEnterValidStock => 'Please enter a valid stock quantity';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get products => 'Products';

  @override
  String get viewProducts => 'View Products';

  @override
  String get recentOrders => 'Recent Orders';

  @override
  String get totalOrders => 'Total Orders';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get pendingOrders => 'Pending Orders';

  @override
  String get lowStockItems => 'Low Stock Items';

  @override
  String get noProducts => 'No products available';

  @override
  String get stockAlertSummary => 'Stock Alert Summary';

  @override
  String get noLowStockItems => 'No items need restocking at this time.';

  @override
  String get adminAccount => 'Admin Account';

  @override
  String get appearance => 'Appearance';

  @override
  String get about => 'About';

  @override
  String get appVersion => 'App Version';

  @override
  String get buildNumber => 'Build Number';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmation => 'Are you sure you want to logout?';
}
