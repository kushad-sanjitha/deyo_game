import 'package:cached_network_image/cached_network_image.dart';
import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class GameCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final VoidCallback onPlay;

  const GameCard({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          // Background Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
              placeholder:
                  (context, url) => Container(
                    color: Colors.black12,
                    child: Center(
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(
                          height: 220,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(117, 255, 255, 255),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),

              errorWidget: (context, url, error) => const Icon(Icons.error),
              memCacheWidth: 320,
              memCacheHeight: 220,
            ),
          ),
          // Dark Gradient Overlay
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [
                    Colors.black.withOpacity(0.5), // Dark at the bottom
                    Colors.transparent, // Transparent at the top
                  ],
                ),
              ),
            ),
          ),
          // Content of the card
          Positioned(
            bottom: 0, // Align to the bottom
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    height: 40,
                    child: PrimaryButton(label: 'Play', onPressed: onPlay, fontSize: 16, borderRadius: 12,),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
