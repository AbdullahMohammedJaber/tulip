import 'package:tulip/core/server/servise.dart';
import 'package:equatable/equatable.dart';

class AdBannerModel extends Equatable {
  final String image;
  final String textAr;
  final String textEn;
  final String subtextAr;
  final String subtextEn;
  final String link;
  final String titleButtonAr;
  final String titleButtonEn;

  const AdBannerModel({
    required this.image,
    required this.textAr,
    required this.textEn,
    required this.subtextAr,
    required this.subtextEn,
    required this.link,
    required this.titleButtonAr,
    required this.titleButtonEn,
  });

  String localizedText(String lang) => lang == 'ar' ? textAr : textEn;

  String localizedSubtext(String lang) => lang == 'ar' ? subtextAr : subtextEn;

  String localizedButtonTitle(String lang) =>
      lang == 'ar' ? titleButtonAr : titleButtonEn;

  /// Builds the ad list from the CMS/Get response, reading only `ad1_*`
  /// and `ad2_*` fields. An ad is skipped when its image is empty; any
  /// other field that is null/empty leaves its widget hidden.
  static List<AdBannerModel> listFromCms(Map<String, dynamic> json) {
    final ads = <AdBannerModel>[];

    for (final index in [1, 2]) {
      final image = json['ad${index}_Image']?.toString().trim() ?? '';
      if (image.isEmpty) continue;

      ads.add(
        AdBannerModel(
          image: ApiService.resolveImageUrl(image),
          textAr: json['ad${index}_Text_Ar']?.toString().trim() ?? '',
          textEn: json['ad${index}_Text_En']?.toString().trim() ?? '',
          subtextAr: json['ad${index}_Subtext_Ar']?.toString().trim() ?? '',
          subtextEn: json['ad${index}_Subtext_En']?.toString().trim() ?? '',
          link: json['ad${index}_Link']?.toString().trim() ?? '',
          titleButtonAr:
              json['ad${index}_Title_Button_Ar']?.toString().trim() ?? '',
          titleButtonEn:
              json['ad${index}_Title_Button_En']?.toString().trim() ?? '',
        ),
      );
    }

    return ads;
  }

  @override
  List<Object?> get props => [
    image,
    textAr,
    textEn,
    subtextAr,
    subtextEn,
    link,
    titleButtonAr,
    titleButtonEn,
  ];
}
