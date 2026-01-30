import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';

class UserProfileHeader extends StatelessWidget {
  final String name;
  final String? profilePicture;

  const UserProfileHeader({super.key, required this.name, this.profilePicture});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning,';
    } else if (hour < 18) {
      return 'Good Afternoon,';
    } else {
      return 'Good Evening,';
    }
  }

  Widget buildAvatar({required String? profilePicture, double radius = 30}) {
    if (profilePicture != null && profilePicture.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(profilePicture),
      );
    } else {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: FluttermojiCircleAvatar(
            backgroundColor: Colors.transparent,
            radius: radius,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190, // You can adjust this height as needed
      width: double.infinity,
      child: Stack(
        children: [
          // Profile Row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                buildAvatar(profilePicture: profilePicture, radius: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getGreeting(), // Dynamically set greeting
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ],
                  ),
                ),
                // Container(
                //   padding: const EdgeInsets.all(12),
                //   decoration: BoxDecoration(
                //     color: Colors.white,
                //     borderRadius: BorderRadius.circular(12),
                //     border: Border.all(
                //       color: const Color(0x1F3F414D), // 12% opacity border
                //       width: 1,
                //     ),
                //   ),
                //   child: SvgPicture.asset(
                //     'assets/icons/notification.svg',
                //     width: 24,
                //     height: 24,
                //   ),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
