import 'package:flutter/material.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';

class TopTitleGeneric extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const TopTitleGeneric({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return TekkoHeaderBar(
      title: title,
      subtitle: subtitle,
      showBack: false,
      trailing: trailing,
    );
  }
}
