// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'هامستر بوس';

  @override
  String get home => 'الرئيسية';

  @override
  String get categories => 'الفئات';

  @override
  String get cart => 'السلة';

  @override
  String get wishlist => 'المفضلة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get search => 'بحث';

  @override
  String get searchProducts => 'ابحث عن المنتجات...';

  @override
  String get searchHint => 'ابحث عن المنتجات';

  @override
  String get brands => 'العلامات التجارية';

  @override
  String get popularProducts => 'المنتجات الشائعة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get noProductsAvailable => 'لا توجد منتجات متاحة';

  @override
  String get summerSale => 'تخفيضات الصيف';

  @override
  String get upTo40Off => 'خصم يصل إلى 40%';

  @override
  String get newArrivals => 'وصل حديثاً';

  @override
  String get checkOutLatest => 'اطلع على أحدث المنتجات';

  @override
  String get freeShipping => 'شحن مجاني';

  @override
  String get onOrdersOver50 => 'للطلبات فوق 50\$';

  @override
  String get shopNow => 'تسوق الآن';

  @override
  String get electronics => 'إلكترونيات';

  @override
  String get fashion => 'أزياء';

  @override
  String get homeCategory => 'المنزل';

  @override
  String get beauty => 'جمال';

  @override
  String get sports => 'رياضة';

  @override
  String get books => 'كتب';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get addedToCart => 'تمت الإضافة إلى السلة';

  @override
  String get viewCart => 'عرض السلة';

  @override
  String get outOfStock => 'نفذ من المخزون';

  @override
  String get inStock => 'متوفر';

  @override
  String onlyLeftInStock(int count) {
    return 'متبقي $count فقط';
  }

  @override
  String get lowStock => 'مخزون منخفض';

  @override
  String get price => 'السعر';

  @override
  String get quantity => 'الكمية';

  @override
  String qtyLabel(int count) {
    return 'الكمية: $count';
  }

  @override
  String get total => 'الإجمالي';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get tax => 'الضريبة';

  @override
  String taxAmount(String rate) {
    return 'الضريبة ($rate%)';
  }

  @override
  String get shipping => 'الشحن';

  @override
  String get free => 'مجاني';

  @override
  String get each => 'للقطعة';

  @override
  String get discount => 'الخصم';

  @override
  String get enterCouponCode => 'أدخل رمز الكوبون';

  @override
  String get apply => 'تطبيق';

  @override
  String couponAppliedSavings(String amount) {
    return 'تم تطبيق الكوبون! وفّرت $amount\$';
  }

  @override
  String get pleaseEnterCouponCode => 'يرجى إدخال رمز الكوبون';

  @override
  String get invalidCouponCode => 'رمز كوبون غير صالح';

  @override
  String get emptyCart => 'سلة التسوق فارغة';

  @override
  String get emptyCartDescription => 'أضف بعض المنتجات إلى سلتك لتراها هنا';

  @override
  String get startShopping => 'ابدأ التسوق';

  @override
  String get clearCart => 'إفراغ السلة';

  @override
  String get clearCartConfirm => 'هل أنت متأكد من إفراغ السلة؟';

  @override
  String get checkout => 'الدفع';

  @override
  String get proceedToCheckout => 'المتابعة للدفع';

  @override
  String get placeOrder => 'تأكيد الطلب';

  @override
  String get orderPlaced => 'تم تقديم الطلب!';

  @override
  String orderPlacedSuccess(int id) {
    return 'تم تقديم الطلب رقم #$id بنجاح!';
  }

  @override
  String get shippingAddress => 'عنوان الشحن';

  @override
  String get enterShippingDetails => 'أدخل تفاصيل الشحن';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get streetAddress => 'عنوان الشارع';

  @override
  String get city => 'المدينة';

  @override
  String get zipCode => 'الرمز البريدي';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get selectPaymentMethod => 'اختر طريقة الدفع المفضلة';

  @override
  String get creditDebitCard => 'بطاقة ائتمان/خصم';

  @override
  String get visaMastercard => 'فيزا، ماستركارد، أمريكان إكسبريس';

  @override
  String get paypal => 'باي بال';

  @override
  String get payWithPaypal => 'ادفع بحساب باي بال الخاص بك';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get payWhenReceive => 'ادفع عند الاستلام';

  @override
  String get cardDetails => 'تفاصيل البطاقة';

  @override
  String get demoMode => 'وضع تجريبي - لا توجد معالجة دفع حقيقية';

  @override
  String get orderReview => 'مراجعة الطلب';

  @override
  String get reviewOrderBefore => 'يرجى مراجعة طلبك قبل التأكيد';

  @override
  String orderItems(int count) {
    return 'عناصر الطلب ($count)';
  }

  @override
  String get continueBtn => 'متابعة';

  @override
  String get back => 'رجوع';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد';

  @override
  String get orderHistoryAppearHere =>
      'سيظهر سجل طلباتك هنا بعد أول عملية شراء.';

  @override
  String get order => 'طلب';

  @override
  String orderNumber(int id) {
    return 'طلب رقم #$id';
  }

  @override
  String items(int count) {
    return '$count عنصر';
  }

  @override
  String get customer => 'العميل';

  @override
  String get user => 'مستخدم';

  @override
  String get unknown => 'غير معروف';

  @override
  String get confirmed => 'مؤكد';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get cancelled => 'ملغي';

  @override
  String get delivered => 'تم التوصيل';

  @override
  String get shipped => 'تم الشحن';

  @override
  String get emptyWishlist => 'قائمة المفضلة فارغة';

  @override
  String get emptyWishlistDescription =>
      'احفظ المنتجات المفضلة بالنقر على أيقونة القلب في أي منتج.';

  @override
  String get browseProducts => 'تصفح المنتجات';

  @override
  String get clearWishlist => 'إفراغ المفضلة';

  @override
  String get clearWishlistConfirm =>
      'هل أنت متأكد من إزالة جميع العناصر من قائمة المفضلة؟';

  @override
  String get addedToWishlist => 'تمت الإضافة إلى المفضلة';

  @override
  String get removedFromWishlist => 'تمت الإزالة من المفضلة';

  @override
  String get saveYourFavorites => 'احفظ مفضلاتك';

  @override
  String get signInToSaveItems =>
      'سجل دخولك لحفظ العناصر المفضلة والوصول إليها في أي وقت.';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String wishlistCount(int count) {
    return 'المفضلة ($count)';
  }

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signInToContinue => 'سجل دخولك للمتابعة';

  @override
  String get signUpToGetStarted => 'أنشئ حساباً للبدء';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get browseAsGuest => 'تصفح كزائر';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get pleaseEnterEmail => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get pleaseEnterValidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get pleaseEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get pleaseConfirmPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get passwordMinLength => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get signOutConfirm => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get welcome => 'مرحباً بك في هامستر بوس';

  @override
  String get signInDescription =>
      'سجل دخولك لتتبع الطلبات وحفظ المفضلة والمزيد.';

  @override
  String get welcomeMessage => 'مرحباً! تم إنشاء حسابك.';

  @override
  String get accountCreated => 'تم إنشاء الحساب! يرجى تسجيل الدخول.';

  @override
  String get settings => 'الإعدادات';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get on => 'مفعّل';

  @override
  String get off => 'معطّل';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get manageNotifications => 'إدارة إعدادات الإشعارات';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get shopping => 'التسوق';

  @override
  String get trackManageOrders => 'تتبع وإدارة طلباتك';

  @override
  String get savedItems => 'العناصر المحفوظة';

  @override
  String get addresses => 'العناوين';

  @override
  String get manageAddresses => 'إدارة عناوين التوصيل';

  @override
  String get admin => 'المسؤول';

  @override
  String get adminPanel => 'لوحة التحكم';

  @override
  String get manageProductsOrders => 'إدارة المنتجات والطلبات';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get allOrders => 'جميع الطلبات';

  @override
  String get lowStockAlerts => 'تنبيهات المخزون';

  @override
  String get productName => 'اسم المنتج';

  @override
  String get description => 'الوصف';

  @override
  String get stock => 'المخزون';

  @override
  String get imageUrl => 'رابط الصورة';

  @override
  String productAdded(String name) {
    return 'تمت إضافة المنتج \"$name\" بنجاح!';
  }

  @override
  String get allProductsWellStocked => 'جميع المنتجات متوفرة بكميات جيدة!';

  @override
  String get noOrdersYetAdmin => 'لا توجد طلبات بعد';

  @override
  String get support => 'الدعم';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get getHelp => 'احصل على المساعدة لحسابك';

  @override
  String get termsConditions => 'الشروط والأحكام';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get version => 'الإصدار';

  @override
  String get comingSoon => 'قريباً!';

  @override
  String get notificationsComingSoon => 'الإشعارات قريباً!';

  @override
  String get addressesComingSoon => 'العناوين قريباً!';

  @override
  String get languageComingSoon => 'إعدادات اللغة قريباً!';

  @override
  String get helpComingSoon => 'مركز المساعدة قريباً!';

  @override
  String get editProfileComingSoon => 'تعديل الملف الشخصي قريباً!';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get clear => 'مسح';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get edit => 'تعديل';

  @override
  String get done => 'تم';

  @override
  String get ok => 'حسناً';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';

  @override
  String get warning => 'تحذير';

  @override
  String get info => 'معلومات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get productDetails => 'تفاصيل المنتج';

  @override
  String reviews(int count) {
    return '$count تقييم';
  }

  @override
  String get readMore => 'اقرأ المزيد';

  @override
  String get showLess => 'عرض أقل';

  @override
  String get noDescription => 'لا يوجد وصف متاح.';

  @override
  String get off20 => 'خصم 20%';

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get goHome => 'الرئيسية';

  @override
  String get goBack => 'رجوع';

  @override
  String get productNotFound => 'المنتج غير موجود';

  @override
  String get filters => 'الفلاتر';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get priceRange => 'نطاق السعر';

  @override
  String get inStockOnly => 'المتوفر فقط';

  @override
  String get noProductsFound => 'لم يتم العثور على منتجات';

  @override
  String get tryAdjustingFilters => 'حاول تعديل الفلاتر أو كلمة البحث';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get checkBackLater => 'تحقق لاحقاً للمنتجات الجديدة';

  @override
  String productsCount(int count) {
    return '$count منتج';
  }

  @override
  String stockLeft(int stock) {
    return 'متبقي $stock';
  }

  @override
  String get required => 'مطلوب';

  @override
  String get pleaseEnterName => 'يرجى إدخال اسمك';

  @override
  String get pleaseEnterAddress => 'يرجى إدخال عنوانك';

  @override
  String get pleaseEnterPhone => 'يرجى إدخال رقم هاتفك';

  @override
  String get pleaseEnterProductName => 'يرجى إدخال اسم المنتج';

  @override
  String get pleaseEnterPrice => 'يرجى إدخال السعر';

  @override
  String get pleaseEnterValidPrice => 'يرجى إدخال سعر صحيح';

  @override
  String get pleaseEnterStock => 'يرجى إدخال كمية المخزون';

  @override
  String get pleaseEnterValidStock => 'يرجى إدخال كمية مخزون صحيحة';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get products => 'المنتجات';

  @override
  String get viewProducts => 'عرض المنتجات';

  @override
  String get recentOrders => 'الطلبات الأخيرة';

  @override
  String get totalOrders => 'إجمالي الطلبات';

  @override
  String get totalRevenue => 'إجمالي الإيرادات';

  @override
  String get pendingOrders => 'طلبات معلقة';

  @override
  String get lowStockItems => 'منتجات قليلة المخزون';

  @override
  String get noProducts => 'لا توجد منتجات';

  @override
  String get stockAlertSummary => 'ملخص تنبيهات المخزون';

  @override
  String get noLowStockItems => 'لا توجد منتجات تحتاج إعادة تخزين حالياً.';

  @override
  String get adminAccount => 'حساب المسؤول';

  @override
  String get appearance => 'المظهر';

  @override
  String get about => 'حول';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get buildNumber => 'رقم البناء';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirmation => 'هل أنت متأكد من تسجيل الخروج؟';
}
