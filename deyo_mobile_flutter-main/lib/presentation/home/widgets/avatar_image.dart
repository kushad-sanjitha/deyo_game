import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ImageWithDelay extends StatefulWidget {
  final String imageUrl;
  final double size;

  const ImageWithDelay({super.key, required this.imageUrl, this.size = 64});

  @override
  State<ImageWithDelay> createState() => _ImageWithDelayState();
}

class _ImageWithDelayState extends State<ImageWithDelay> {
  bool _isImageReady = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      setState(() {
        _isImageReady = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: widget.size / 2,
      backgroundColor: Colors.transparent,
      child: ClipOval(
        child:
            _isImageReady
                ? AnimatedOpacity(
                  opacity: _isImageReady ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 600),
                  child: CachedNetworkImage(
                    imageUrl: widget.imageUrl,
                    width: widget.size,
                    height: widget.size,
                    fit: BoxFit.cover,
                    placeholder:
                        (context, url) => Container(
                          color: Colors.black12,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),

                    errorWidget:
                        (context, url, error) => const Icon(Icons.error),
                    memCacheWidth: widget.size.toInt(),
                    memCacheHeight: widget.size.toInt(),
                  ),
                )
                : Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    color: const Color.fromARGB(27, 255, 255, 255),
                  ),
                ),
      ),
    );
  }
}
