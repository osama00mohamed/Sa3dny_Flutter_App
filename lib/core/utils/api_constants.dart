// FILE: lib/core/utils/api_constants.dart

class ApiConstants {
  static const String baseUrl =
      "https://recite-slander-riverboat.ngrok-free.dev";

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String registerCustomer = "/api/auth/register/customer";
  static const String login            = "/api/auth/login";

  // ── Customer Requests ──────────────────────────────────────────────────────
  static const String createRequest = "/api/Customer/request";
  static const String allRequests   = "/api/Customer/all-requests";

  static String customerRequests(String customerId) =>
      "/api/Customer/customer/$customerId/requests";

  static String offersForRequest(String requestId) =>
      "/api/Customer/$requestId/offers";

  // ── Customer Actions ───────────────────────────────────────────────────────
  static const String approveOffer = "/api/Customer/customer-approve";
  static const String payRequest   = "/api/Customer/customer-pay";

  // ── Chat ───────────────────────────────────────────────────────────────────
  /// POST FormData { RequestId, SenderId, SenderName, Message?, File? }
  static const String sendMessage = "/api/Customer/chat/send";

  /// GET → list of messages with fileUrl, fileName, messageType
  static String getMessages(String requestId) =>
      "/api/Customer/chat/$requestId";

  /// ✅ GET → download file attached to a message
  static String downloadChatFile(String messageId) =>
      "/api/Customer/chat/file/$messageId";

  // ── Payment Proof ──────────────────────────────────────────────────────────
  static const String submitPaymentProof = "/api/Customer/submit";

  // ── Points ─────────────────────────────────────────────────────────────────
  static String getPoints(String customerId) =>
      "/api/Customer/points/$customerId";

  // ── Admin Chat Control ─────────────────────────────────────────────────────
  /// POST → Admin opens chat
  static String adminOpenChat(String requestId) =>
      "/api/admin/chat/open/$requestId";

  /// POST → Admin closes chat
  static String adminCloseChat(String requestId) =>
      "/api/admin/chat/close/$requestId";
}