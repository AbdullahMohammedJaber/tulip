import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppIconName {
  home('bottom_home.svg', width: 26, height: 26),
  cart('bottom_cart.svg', width: 27, height: 28),
  profile('bottom_profile.svg', width: 18, height: 19),
  notification('notification.svg'),
  filter('filter.svg', width: 20, height: 20),
  search('search.svg'),
  order('my_order.svg', width: 30, height: 30),
  personalInfo('profile.svg', width: 20, height: 20),
  heartOutline('heart_outline.svg', width: 28, height: 25),
  heartFilled('heart_filled.svg'),
  share('share.svg'),
  close('close.svg'),
  back('back.svg'),
  arrow('arrow.svg'),
  lock('lock.svg'),
  phone('phone.svg'),
  sms('sms.svg'),
  delivery('delivery.svg'),
  securePayment('secure_payment.svg'),
  returnPolicy('return_policy.svg'),
  star('star.svg'),
  starFilled('star_filled.svg'),
  chevronDown('chevron_down.svg'),
  storefront('storefront.svg'),
  language('language.svg'),
  privacy('privacy.svg'),
  legal('legal.svg'),
  support('support.svg'),
  info('info.svg'),
  theme('theme.svg'),
  settings('setting.svg'),
  logout('logout.svg'),
  edit('edit.svg'),
  delete('trash.svg'),
  plus('plus.svg', width: 12, height: 12),
  minus('minus.svg', width: 12, height: 12);

  final String asset;
  final double width;
  final double height;

  const AppIconName(this.asset, {this.width = 24, this.height = 24});
}

class AppIcon extends StatelessWidget {
  final AppIconName name;
  final double? size;
  final Color? color;

  const AppIcon(this.name, {super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final aspectRatio = name.width / name.height;
    final height = size ?? name.height;
    final width = size == null ? name.width : size! * aspectRatio;

    return Center(
      child: SvgPicture.asset(
        'assets/icons/${name.asset}',
        width: width,
        height: height,
        colorFilter:
            color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      ),
    );
  }
}
