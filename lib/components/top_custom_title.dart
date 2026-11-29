import 'package:flutter/material.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';

class TopCustomTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const TopCustomTitle({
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
      showBack: true,
      trailing: trailing,
    );
  }
}
