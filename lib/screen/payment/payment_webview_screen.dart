import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/widgets/app_title_bar.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Keywords looked for in the gateway's redirect URL once the user leaves
/// the payment page, used to auto-close this screen when no exact
/// callback contract is known ahead of time.
const _successUrlKeywords = [
  'success',
  'approved',
  'complete',
  'thankyou',
  'thank-you',
];
const _failureUrlKeywords = ['fail', 'declined', 'cancel', 'error'];

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;

  const PaymentWebViewScreen({super.key, required this.paymentUrl});

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  double _progress = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.white)
          ..setNavigationDelegate(
            NavigationDelegate(
              onProgress: (progress) {
                if (mounted) setState(() => _progress = progress / 100);
              },
              onPageFinished: (url) => _maybeAutoClose(url),
              onNavigationRequest: (request) {
                _maybeAutoClose(request.url);
                return NavigationDecision.navigate;
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _maybeAutoClose(String url) {
    if (_closing || !mounted) return;
    final lower = url.toLowerCase();

    final isSuccess = _successUrlKeywords.any(lower.contains);
    final isFailure = !isSuccess && _failureUrlKeywords.any(lower.contains);
    if (!isSuccess && !isFailure) return;

    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop(isSuccess);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTitleBar(
        title: context.tr('complete_payment'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(false),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 1)
            LinearProgressIndicator(
              value: _progress == 0 ? null : _progress,
              minHeight: 3,
              backgroundColor: ColorManager.primaryColor.withValues(alpha: .12),
              color: ColorManager.primaryColor,
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
