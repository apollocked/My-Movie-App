import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:url_launcher/url_launcher.dart';

class PlayTrailerButton extends StatelessWidget {
  final String? trailerKey;

  const PlayTrailerButton({super.key, this.trailerKey});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: trailerKey == null
            ? null
            : () async {
                final url =
                    Uri.parse('https://www.youtube.com/watch?v=$trailerKey');
                try {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } catch (e) {
                  debugPrint('PlayTrailerButton.launchUrl error: $e');
                  await launchUrl(url, mode: LaunchMode.platformDefault);
                }
              },
        icon: const Icon(Icons.play_arrow_rounded, size: 26),
        label: Text(t.movie_detail.watch_trailer),
      ),
    );
  }
}
