
import 'package:flutter/material.dart';

class LeaderboardListItem extends StatelessWidget {
  final int rank;
  final String name;
  final int score;
  final String fluttermoji;

  const LeaderboardListItem({
    super.key,
    required this.rank,
    required this.name,
    required this.score,
    required this.fluttermoji,
  });

  @override
  Widget build(BuildContext context) {
    //print("fluttermoji ${FluttermojiCache.getCachedSvg(fluttermoji)}");
    return RepaintBoundary(
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Rank number (left)
            SizedBox(
              width: 36,
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF3990FF),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.network(
                  fluttermoji,
                  height: 48,
                  width: 48,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.network(
                      'https://www.pngall.com/wp-content/uploads/5/User-Profile-Transparent.png', // Your default image path
                      height: 48,
                      width: 48,
                    );
                  },
                )
                // child: FutureBuilder<Uint8List>(
                //   future: FluttermojiCache.getCachedPng(''),
                //   builder: (context, snapshot) {
                //     if (snapshot.hasData) {
                //       return Image.memory(
                //         snapshot.data!,
                //         width: 48,
                //         height: 48,
                //       );
                //     }
                //     return const SizedBox(width: 48, height: 48); // Placeholder
                //   },
                // ),
                // child: SvgPicture.string(
                //   FluttermojiCache.getCachedSvg(fluttermoji),
                //   key: ValueKey(fluttermoji),
                //   width: 48,
                //   height: 48,
                //   fit: BoxFit.cover,
                //   cacheColorFilter: true,
                //   clipBehavior: Clip.none, // Disable clipping if not needed
                //   allowDrawingOutsideViewBox: true, // Improves rendering speed
                // ),
              ),
            ),
            const SizedBox(width: 16),
            // Name (expanded to take available space)
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Score (right)
            SizedBox(
              width: 60,
              child: Text(
                '$score',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Color(0xFF3990FF),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
