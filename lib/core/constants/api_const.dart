class ApiConst {
  // static String baseUrl = 'https://vtc-sahra.onrender.com';
  // static String baseUrl = 'http://localhost:3000';
  static String baseUrl = 'https://vtc-api.houssameddine.dev';

  // Auth
  static String login = '/api/v1/admin/auth/login';
  static String registerAdmin = '/api/v1/admin/auth/register';
  static String registerDriver = '/api/v1/admin/register-driver';
  static String refreshToken = '/api/v1/admin/auth/refreshToken';
  static String changePassword = '/api/v1/admin/auth/change-password';

  // Gift Cards
  static String giftCards = '/api/v1/giftcards';
  static String giftCardByCode(String code) => '/api/v1/giftcards/$code';
  static String redeemGiftCard = '/api/v1/giftcards/redeem';

  // Wallet
  static String creditWallet = '/api/v1/wallet/credit';
  static String debitWallet = '/api/v1/wallet/debit';

  // Profile
  static String profile = '/api/v1/admin/profile';
  static String profilePhoto = '/api/v1/admin/photo';

  // Document Review (admin)
  static const String documentsAdmin = '/api/v1/docs/admin';
  static String documentsAdminByUser(String userId) =>
      '/api/v1/docs/admin/$userId';
  static String documentReview(String id) => '/api/v1/docs/admin/$id/review';

  /// Resolves a backend-relative path (e.g. `uploads/documents/a.jpg`) to an
  /// absolute URL against [baseUrl]. Absolute URLs pass through unchanged.
  static String resolveUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final suffix = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$suffix';
  }
}
