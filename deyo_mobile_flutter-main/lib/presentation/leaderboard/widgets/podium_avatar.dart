import 'package:flutter/material.dart';

class PodiumAvatar extends StatelessWidget {
  final String fluttermoji;
  final String name;
  final int score;
  final int rank; // 1, 2, or 3
  final double avatarSize;

  const PodiumAvatar({
    required this.fluttermoji,
    required this.name,
    required this.score,
    required this.rank,
    required this.avatarSize,
    super.key,
  });

  String get badgeAsset {
    switch (rank) {
      case 1:
        return 'assets/images/top-1-badge.png';
      case 2:
        return 'assets/images/top-2-badge.png';
      case 3:
        return 'assets/images/top-3-badge.png';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
           clipBehavior: Clip.none, 
          alignment: Alignment.topCenter,
          children: [
            CircleAvatar(
              radius: avatarSize,
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.network(fluttermoji,width: avatarSize * 2,height: avatarSize * 2,errorBuilder: (context, error, stackTrace) {
                  return Image.network(
                    'https://www.pngall.com/wp-content/uploads/5/User-Profile-Transparent.png', // Your default image path
                    height: 48,
                    width: 48,
                  );
                },),
                // child: SvgPicture.string(
                //   FluttermojiFunctions().decodeFluttermojifromString(fluttermoji),
                //   width: avatarSize * 2,
                //   height: avatarSize * 2,
                //   fit: BoxFit.cover,
                // ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              bottom: -60,
              child: Image.asset(
                badgeAsset,
                width: 40,
                height: 40,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 57, 143, 255),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            score.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
