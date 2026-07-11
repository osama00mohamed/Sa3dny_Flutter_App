class ApiConstants {
  static const String baseUrl =
      "https://recite-slander-riverboat.ngrok-free.dev";

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String registerCustomer    = "/api/auth/register/customer";
  static const String login               = "/api/auth/login";
  static const String registerProvider    = '/api/auth/register/provider';
  static const String checkProviderStatus = '/api/auth/provider-status';

  // ── Customer Requests ──────────────────────────────────────────────────────
  static const String createRequest          = "/api/Customer/request";
  static const String allRequests            = "/api/Customer/all-requests";
  static const String providerRequestPayment = "/api/provider-requests/request-payment";
  static String customerProfile(String id) =>
    "/api/Customer/profile/$id";

static const String uploadCustomerProfileImage =
    "/api/Customer/profile/upload-image";

static const String uploadProviderProfileImage =
    "/api/provider-requests/profile/upload-image";

  static String customerRequests(String customerId) =>
      "/api/Customer/customer/$customerId/requests";

  static String offersForRequest(String requestId) =>
      "/api/Customer/$requestId/offers";


static String getRequestStatus(String requestId) =>
    "/api/provider-requests/request-status/$requestId"; 

  // ── Customer Actions ───────────────────────────────────────────────────────
  static const String approveOffer = "/api/Customer/customer-approve";
  static const String payRequest   = "/api/Customer/customer-pay";

  // ── Chat (Customer) ────────────────────────────────────────────────────────
  static const String sendMessage = "/api/Customer/chat/send";

  static String getMessages(String requestId) =>
      "/api/Customer/chat/$requestId";

  static String downloadChatFile(String messageId) =>
      "/api/Customer/chat/file/$messageId";

  // ── Payment Proof ──────────────────────────────────────────────────────────
  static const String submitPaymentProof = "/api/Customer/submit";

  // ── Points ─────────────────────────────────────────────────────────────────
  static String getPoints(String customerId) =>
      "/api/Customer/points/$customerId";

  // ── Admin Chat Control ─────────────────────────────────────────────────────
  static String adminOpenChat(String requestId) =>
      "/api/admin/chat/open/$requestId";

  static String adminCloseChat(String requestId) =>
      "/api/admin/chat/close/$requestId";

  // ── Provider ───────────────────────────────────────────────────────────────
  static const String providerRequests             = "/api/provider-requests/requests";
  static const String providerSendOffer            = "/api/provider-requests/offer";
  static const String providerMyOffers             = "/api/provider-requests/my-offers";
  static const String providerNotifications        = "/api/provider-requests/my-notifications";
  static const String providerMarkNotificationRead = "/api/provider-requests/notifications/mark-read";
  static const String providerConversations        = "/api/provider-requests/conversations";
  static const String providerChatSend             = "/api/provider-requests/chat/send";
  static const String providerProfile              = "/api/provider-requests/profile";

  static String providerChatMessages(String requestId) =>
      "/api/provider-requests/chat/$requestId";

  static String providerChatFile(String messageId) =>
      "/api/provider-requests/chat/file/$messageId";
}