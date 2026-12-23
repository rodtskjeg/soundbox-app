import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/controls.dart';

Future<void> openLink(BuildContext context, String link) async {
  final uri = Uri.tryParse(link);
  var opened = false;
  // Links can come from the internet, so only web addresses are opened.
  if (uri != null && (uri.isScheme('https') || uri.isScheme('http'))) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception catch (error) {
      debugPrint('Could not open a link: $error');
    }
  }
  if (!opened && context.mounted) {
    showMessage(context, 'This link can’t be opened.');
  }
}
