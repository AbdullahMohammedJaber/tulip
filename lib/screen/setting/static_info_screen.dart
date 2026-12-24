import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/app_shimmer.dart';
import 'package:tulip/core/widgets/app_title_bar.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:tulip/utils/services/toast_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

enum CmsSection { aboutUs, privacyPolicy, termsConditions }

class StaticInfoScreen extends StatefulWidget {
  final String titleKey;
  final String bodyKey;
  final CmsSection? cmsSection;
  final bool showContactLinks;

  const StaticInfoScreen({
    super.key,
    required this.titleKey,
    required this.bodyKey,
    this.cmsSection,
    this.showContactLinks = false,
  });

  @override
  State<StaticInfoScreen> createState() => _StaticInfoScreenState();
}

class _StaticInfoScreenState extends State<StaticInfoScreen> {
  late final Future<_StaticPage?>? _staticPageFuture;

  @override
  void initState() {
    super.initState();
    final cmsSection = widget.cmsSection;
    _staticPageFuture =
        cmsSection == null ? null : _StaticPageRepository().getPage(cmsSection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTitleBar(title: context.tr(widget.titleKey)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Center(
          child: ConstrainedBox(
            // Readable measure on tablets.
            constraints: const BoxConstraints(maxWidth: 680),
            child:
                widget.showContactLinks
                    ? _ContactLinksView(links: AppStorage.contactSettings)
                    : _staticPageFuture == null
                    ? _StaticPageCard(child: _localBody(context))
                    : FutureBuilder<_StaticPage?>(
                      future: _staticPageFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const _StaticPageSkeleton();
                        }

                        if (snapshot.hasError || snapshot.data == null) {
                          return _StaticPageCard(
                            child: Text(
                              context.tr('unable_to_load'),
                              style: TextStyle(
                                fontSize: 15,
                                color: AppDesign.mutedText(context),
                              ),
                            ),
                          );
                        }

                        return _StaticPageCard(
                          child: Html(
                            data: snapshot.data!.content,
                            style: _htmlStyle(context),
                          ),
                        );
                      },
                    ),
          ),
        ),
      ),
    );
  }

  Map<String, Style> _htmlStyle(BuildContext context) {
    final text = AppDesign.strongText(context);
    return {
      'body': Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        color: text,
        fontSize: FontSize(16),
        lineHeight: const LineHeight(1.65),
        fontFamily: 'Tajawal',
      ),
      'h1': Style(fontSize: FontSize(22), fontWeight: FontWeight.w800),
      'h2': Style(fontSize: FontSize(19), fontWeight: FontWeight.w800),
      'h3': Style(fontSize: FontSize(17), fontWeight: FontWeight.w700),
      'a': Style(
        color: AppDesign.accentText(context),
        textDecoration: TextDecoration.underline,
      ),
    };
  }

  Widget _localBody(BuildContext context) {
    return Text(
      context.tr(widget.bodyKey),
      style: TextStyle(
        fontSize: 16,
        height: 1.65,
        color: AppDesign.strongText(context),
      ),
    );
  }
}

class _StaticPageSkeleton extends StatelessWidget {
  const _StaticPageSkeleton();

  @override
  Widget build(BuildContext context) {
    return _StaticPageCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final factor in const [1.0, .92, .97, .6, 1.0, .85, .4]) ...[
            FractionallySizedBox(
              widthFactor: factor,
              child: const ShimmerBox(width: double.infinity, height: 14),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _ContactLinksView extends StatelessWidget {
  final Map<String, String> links;

  const _ContactLinksView({required this.links});

  @override
  Widget build(BuildContext context) {
    if (links.isEmpty) {
      return _StaticPageCard(
        child: Text(
          context.tr('no_contact_info'),
          style: TextStyle(fontSize: 15, color: AppDesign.mutedText(context)),
        ),
      );
    }

    final entries = links.entries.toList();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppDesign.cardDecoration(context),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            _ContactTile(name: entries[i].key, value: entries[i].value),
            if (i < entries.length - 1)
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: AppDesign.borderColor(context),
              ),
          ],
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final String name;
  final String value;

  const _ContactTile({required this.name, required this.value});

  @override
  Widget build(BuildContext context) {
    final strong = AppDesign.strongText(context);
    final muted = AppDesign.mutedText(context);

    return Semantics(
      button: true,
      link: true,
      child: InkWell(
        onTap: () => _openContactValue(context, name, value),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: AppDesign.surfaceMuted(context),
                  borderRadius: BorderRadius.circular(AppDesign.radiusMd),
                ),
                child: Icon(_contactIcon(name), color: strong, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _contactLabel(name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: strong,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: muted,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.open_in_new_rounded, color: muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaticPageCard extends StatelessWidget {
  final Widget child;

  const _StaticPageCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppDesign.cardDecoration(context),
      child: child,
    );
  }
}

class _StaticPageRepository {
  final HttpClient _httpClient;

  _StaticPageRepository({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient();

  Future<_StaticPage?> getPage(CmsSection section) async {
    final result = await _httpClient.request<_StaticPage?>(
      path: ApiService.cms,
      method: RequestMethode.GET.name,
      withAuth: false,
      converter:
          (json) =>
              json is Map
                  ? _StaticPage.fromJson(
                    Map<String, dynamic>.from(json),
                    section,
                  )
                  : null,
    );

    if (!result.isSuccess) {
      throw Exception(result.message?.toString() ?? 'Unable to load page');
    }

    return result.data;
  }
}

class _StaticPage {
  final String content;

  const _StaticPage({required this.content});

  factory _StaticPage.fromJson(Map<String, dynamic> json, CmsSection section) {
    final (arKey, enKey) = switch (section) {
      CmsSection.aboutUs => ('about_Us_Ar', 'about_Us_En'),
      CmsSection.privacyPolicy => ('privacy_Policy_Ar', 'privacy_Policy_En'),
      CmsSection.termsConditions => (
        'terms_Conditions_Ar',
        'terms_Conditions_En',
      ),
    };

    final isArabic = AppStorage.lang == 'ar';
    final primary = json[isArabic ? arKey : enKey]?.toString().trim();
    final fallback = json[isArabic ? enKey : arKey]?.toString().trim();

    return _StaticPage(
      content: _cleanHtmlContent(
        (primary?.isNotEmpty ?? false) ? primary! : (fallback ?? ''),
      ),
    );
  }
}

Future<void> _openContactValue(
  BuildContext context,
  String name,
  String value,
) async {
  final uri = _contactUri(name, value);
  if (uri == null) {
    _showOpenLinkError(context);
    return;
  }

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    _showOpenLinkError(context);
  }
}

Uri? _contactUri(String name, String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;

  if (name.toLowerCase() == 'email' && !trimmed.startsWith('mailto:')) {
    return Uri(scheme: 'mailto', path: trimmed);
  }

  if (name.toLowerCase() == 'phone' && !trimmed.startsWith('tel:')) {
    return Uri(scheme: 'tel', path: trimmed);
  }

  if (name.toLowerCase() == 'whatsapp' && !trimmed.startsWith('http')) {
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isNotEmpty) return Uri.parse('https://wa.me/$digits');
  }

  if (name.toLowerCase() == 'address') {
    final direct = Uri.tryParse(trimmed);
    if (direct != null && direct.hasScheme) return direct;
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': trimmed,
    });
  }

  final parsed = Uri.tryParse(trimmed);
  if (parsed == null) return null;
  if (parsed.hasScheme) return parsed;

  return Uri.tryParse('https://$trimmed');
}

void _showOpenLinkError(BuildContext context) {
  showMessage(context.tr('unable_to_open_link'), value: false);
}

String _contactLabel(String key) {
  switch (key.toLowerCase()) {
    case 'facebook':
      return 'Facebook';
    case 'instagram':
      return 'Instagram';
    case 'tiktok':
      return 'TikTok';
    case 'x':
      return 'X';
    case 'snapchat':
      return 'Snapchat';
    case 'youtube':
      return 'YouTube';
    case 'whatsapp':
      return 'WhatsApp';
    case 'email':
      return 'Email';
    case 'phone':
      return 'Phone';
    case 'address':
      return 'Address';
    default:
      return key;
  }
}

IconData _contactIcon(String key) {
  switch (key.toLowerCase()) {
    case 'facebook':
      return Icons.facebook;
    case 'instagram':
      return Icons.camera_alt_outlined;
    case 'tiktok':
      return Icons.music_note;
    case 'x':
      return Icons.alternate_email;
    case 'snapchat':
      return Icons.camera_outlined;
    case 'youtube':
      return Icons.smart_display_outlined;
    case 'whatsapp':
      return Icons.chat_outlined;
    case 'email':
      return Icons.email_outlined;
    case 'phone':
      return Icons.phone_outlined;
    case 'address':
      return Icons.location_on_outlined;
    default:
      return Icons.link;
  }
}

String _cleanHtmlContent(String html) {
  var content = html.trim();
  if (content.isEmpty) return content;

  content = content.replaceAll(
    RegExp(r'<!doctype[^>]*>', caseSensitive: false),
    '',
  );
  content = content.replaceAll(
    RegExp(r'<head[\s\S]*?</head>', caseSensitive: false),
    '',
  );
  content = content.replaceAll(
    RegExp(r'<script[\s\S]*?</script>', caseSensitive: false),
    '',
  );
  content = content.replaceAll(
    RegExp(r'<style[\s\S]*?</style>', caseSensitive: false),
    '',
  );

  final bodyMatch = RegExp(
    r'<body[^>]*>([\s\S]*?)</body>',
    caseSensitive: false,
  ).firstMatch(content);
  if (bodyMatch != null) {
    content = bodyMatch.group(1)?.trim() ?? content;
  }

  content = content.replaceAll(
    RegExp(r'</?html[^>]*>', caseSensitive: false),
    '',
  );
  content = content.replaceAll(
    RegExp(r'</?body[^>]*>', caseSensitive: false),
    '',
  );

  return content;
}
