import 'dart:io';
import 'dart:typed_data';

import 'package:deyo_mobile/constants/utils.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiFunctions.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

Future<void> initUserAvatar(BuildContext context) async {
  final userProvider = context.read<UserProvider>();
  final user = userProvider.user;

  if (user.profilePicture != null && user.profilePicture!.isNotEmpty) {
    return;
  }

  try {
    final encodedString =
        await FluttermojiFunctions().encodeMySVGtoString();
    final decodeString =
        await FluttermojiFunctions().decodeFluttermojifromString(encodedString);

    Uint8List? im = await svgToPng(decodeString);

    if (im != null) {
      final tempDir = await getTemporaryDirectory();
      final pngFile = File('${tempDir.path}/${user.id}_avatar.png');
      await pngFile.writeAsBytes(im);

      await userProvider.updateUserProfile(
        {
          'fluttermoji': encodedString,
        },
        pngFile,
      );
    }
  } catch (e) {
    debugPrint("Avatar init failed: $e");
  }
}

