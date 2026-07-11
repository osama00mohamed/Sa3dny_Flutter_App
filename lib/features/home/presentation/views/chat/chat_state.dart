import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'chat_view.dart';

class ChatStateMixin extends State<ChatView> {
  final messageCtrl = TextEditingController();
  final scrollCtrl  = ScrollController();

  List<dynamic> messages          = [];
  late String   currentStatus;
  bool          isSending         = false;
  bool          isLoadingMessages = true;
  bool          isUploadingFile   = false;
  bool          paymentPending    = false;
  String?       currentUserId;
  String?       currentUserName;
  Timer?        refreshTimer;

  String currentPrice = '0';

  // ── Status helpers ──────────────────────────────────────────────────────────
  bool get isRejected => currentStatus == 'PaymentRejected';


  bool get canChat   => currentStatus == 'ChatOpen' && !paymentPending && !isRejected;


  bool get isPending => currentStatus == 'PaymentSubmitted' && !paymentPending;


  bool get isClosed  => currentStatus == 'ChatClosed';

 
  bool get needsPay  => currentStatus == 'Approved From Customer';

  bool get isAdditionalPending => currentStatus == 'PaymentSubmitted' && paymentPending == false;

  static const bg       = Color(0xFFF0F4F3);
  static const primary  = Color(0xFF007052);
  static const myBubble = Color(0xFF007052);
  static const surface  = Colors.white;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.status;
    currentPrice  = widget.price;
    _init();
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    messageCtrl.dispose();
    scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    currentUserId   = await TokenStorage.getUserId();
    currentUserName = await TokenStorage.getName();
    await fetchMessages();
    startPolling();
  }

  void startPolling() {
    refreshTimer?.cancel();
    refreshTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => fetchMessages(),
    );
  }

 Future<void> fetchMessages() async {
  try {
    final results = await Future.wait([
      DioClient.dio.get(ApiConstants.getMessages(widget.requestId)),
      DioClient.dio.get(ApiConstants.getRequestStatus(widget.requestId)),
    ]);

    if (!mounted) return;

    final newMessages      = results[0].data as List<dynamic>;
    final statusData       = results[1].data as Map<String, dynamic>;
    final backendStatus    = statusData['status'] as String? ?? currentStatus;
    final additionalAmount = statusData['additionalAmount'];
    final rejectedAmount   = statusData['rejectedAmount']; 

    final bool hasUnpaidAdditional =
        additionalAmount != null &&
        additionalAmount.toString() != 'null' &&
        additionalAmount.toString() != '0' &&
        double.tryParse(additionalAmount.toString()) != null &&
        double.parse(additionalAmount.toString()) > 0;

 
    String newPrice;
    if (backendStatus == 'PaymentRejected' &&
        rejectedAmount != null &&
        rejectedAmount.toString() != 'null' &&
        rejectedAmount.toString() != '0' &&
        double.tryParse(rejectedAmount.toString()) != null &&
        double.parse(rejectedAmount.toString()) > 0) {

      newPrice = rejectedAmount.toString()
          .replaceAll(RegExp(r'\.0+$'), '');
    } else if (hasUnpaidAdditional) {

      newPrice = additionalAmount.toString()
          .replaceAll(RegExp(r'\.0+$'), '');
    } else {

      newPrice = widget.price;
    }

    setState(() {
      messages          = newMessages;
      isLoadingMessages = false;
      currentStatus     = backendStatus;
      currentPrice      = newPrice;
      paymentPending    = hasUnpaidAdditional && backendStatus == 'ChatOpen';
    });

    scrollToBottom();
  } catch (_) {
    if (mounted) setState(() => isLoadingMessages = false);
  }
}

  Future<void> sendText() async {
    final text = messageCtrl.text.trim();
    if (text.isEmpty || isSending) return;
    setState(() => isSending = true);
    messageCtrl.clear();
    try {
      final formData = FormData.fromMap({
        'RequestId':  widget.requestId,
        'SenderId':   currentUserId ?? '',
        'SenderName': currentUserName ?? 'Customer',
        'Message':    text,
      });
      await DioClient.dio.post(ApiConstants.sendMessage, data: formData);
      await fetchMessages();
    } catch (_) {
      snack(S.of(context).send_message_fail, Colors.red);
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  Future<void> sendFile(File file, String fileName, String mimeType) async {
    setState(() => isUploadingFile = true);
    try {
      final formData = FormData.fromMap({
        'RequestId':  widget.requestId,
        'SenderId':   currentUserId ?? '',
        'SenderName': currentUserName ?? 'Customer',
        'File': await MultipartFile.fromFile(
          file.path,
          filename:    fileName,
          contentType: DioMediaType.parse(mimeType),
        ),
      });
      await DioClient.dio.post(ApiConstants.sendMessage, data: formData);
      await fetchMessages();
    } catch (_) {
      snack(S.of(context).send_message_fail, Colors.red);
    } finally {
      if (mounted) setState(() => isUploadingFile = false);
    }
  }

  Future<void> pickImage() async {
    Navigator.pop(context);
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery, imageQuality: 80,
    );
    if (picked == null) return;
    final ext  = picked.name.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';
    await sendFile(File(picked.path), picked.name, mime);
  }

  Future<void> pickAnyFile() async {
    Navigator.pop(context);
    final result = await FilePicker.pickFiles(
      type: FileType.any, allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    final pf   = result.files.single;
    final mime = pf.extension != null
        ? mimeFromExt(pf.extension!)
        : 'application/octet-stream';
    await sendFile(File(pf.path!), pf.name, mime);
  }

  String mimeFromExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':  return 'application/pdf';
      case 'doc':  return 'application/msword';
      case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'png':  return 'image/png';
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      default:     return 'application/octet-stream';
    }
  }

  Future<void> downloadAndOpen(dynamic msg) async {
    final fileUrl  = msg['fileUrl'] as String?;
    final fileName = msg['fileName'] as String? ?? 'file';
    if (fileUrl == null) return;
    snack(S.of(context).downloading_file, primary);
    try {
      final dir      = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/$fileName';
      await DioClient.dio.download(
          '${ApiConstants.baseUrl}$fileUrl', savePath);
      await OpenFile.open(savePath);
    } catch (_) {
      snack(S.of(context).download_failed, Colors.red);
    }
  }

  void snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:         Text(msg),
      backgroundColor: color,
      behavior:        SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve:    Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => throw UnimplementedError();
}