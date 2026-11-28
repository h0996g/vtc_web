class RouteNames {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String giftCards = '/dashboard/gift-cards';
  static const String createGiftCard = '/dashboard/gift-cards/new';
  static const String wallet = '/dashboard/wallet';
  static const String createAdmin = '/dashboard/admins/new';
  static const String createDriver = '/dashboard/drivers/new';
  static const String documentReview = '/dashboard/document-review';
  static String documentReviewDetail(String userId) =>
      '/dashboard/document-review/$userId';
  static const String profile = '/dashboard/profile';
  static const String changePassword = '/dashboard/change-password';
}
