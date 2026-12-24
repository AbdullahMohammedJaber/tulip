bool testMode = false;

class ApiService {
  ApiService._();

  static const String domain = "https://api.tstore4u.com/";
  static const String baseUrl = "https://api.tstore4u.com/api/";
  static const String login = "Auth/login";
  static const String signup = "Auth/register";
  static const String confirmEmail = "Auth/VerifyOtp";
  static const String resendOtp = "Auth/resend-otp";
  static const String forgotPassword = "Auth/ForgotPassword";
  static const String verifyResetCode = "Auth/verify-reset-code";
  static const String resetPassword = "Auth/ResetPassword";
  static const String externalLogin = "Auth/external-login";
  static const String logout = "Auth/Logout";
  static const String deleteMyAccount = "Auth/DeleteMyAccount";
  static const String categories = "Category/GetPaged";
  static const String products = "Product/GetStoreProducts";
  static const String wishlist = "Wishlist/GetWishlist";
  static const String wishlistAdd = "Wishlist/Add";
  static const String wishlistRemove = "Wishlist/Remove";
  static const String profile = "Profile";
  static const String profileMe = "profile/me";
  static const String cart = "Cart/GetMyCart";
  static const String cartCoupon = "Coupon/ValidateCoupon";
  static const String cartAddToCart = "Cart/AddToCart";
  static const String cartUpdateQuantity = "Cart/UpdateQuantity";
  static const String cartRemoveItem = "Cart/RemoveItem";
  static const String cartClearCart = "Cart/ClearCart";
  static const String saveNotificationToken = "Notification/SaveToken";
  static const String addresses = "Address/GetMyAddresses";
  static const String addressCreate = "Address/Create";
  static const String deliveryAreas = "Delivery/GetAvailableAreas";
  static const String checkout = "Order/CreateOrder";
  static const String createPayment = "Payments/CreatePayment";
  static const String myOrders = "Order/GetMyOrders";
  static const String orderDetails = "Order/GetMyOrderById";
  static const String notifications = "Notification/GetMyNotifications";
  static const String contactUs = "StaticPages/contact-us";
  static const String settings = "SystemSettings/Get";
  static const String cms = "CMS/Get";

  static const String productDetails = "Product/GetStoreProductById";

  /// Resolves a server-relative media path (e.g. "ProductImages/x.webp")
  /// returned by the API into a full displayable URL: `$domain/img/$path`.
  /// Already-absolute URLs and local asset paths are returned unchanged.
  static String resolveImageUrl(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('assets/')) return trimmed;
    final normalized = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '${domain}img/$normalized';
  }
}
