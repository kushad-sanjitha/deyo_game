import 'package:deyo_mobile/presentation/leaderboard/widgets/leaderboard_list_item.dart';
import 'package:deyo_mobile/presentation/leaderboard/widgets/podium_avatar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deyo_mobile/providers/user/all_users_provider.dart';

import '../../../data/models/user.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    // precacheImage(AssetImage('assets/images/podium.webp'), context);
    // Fetch users on screen load
    Provider.of<AllUsersProvider>(context, listen: false).fetchAllUsers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Move precacheImage here
    precacheImage(
      const AssetImage('assets/images/podium.webp'), // Replace with your image path
      context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Leaderboard',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        centerTitle: true,
      ),
      body: SafeArea(
        bottom: true,
        child: Consumer<AllUsersProvider>(
          builder: (context, usersProvider, _) {
            final users = usersProvider.users;
            final topUsers =
                List.generate(3, (i) => i < users.length ? users[i] : null);

            List<User> restUsers = usersProvider.users.length > 3
                ? usersProvider.users.sublist(3)
                : [];

            return SingleChildScrollView(
              child: Column(
                children: [
                  _PodiumSection(topUsers: topUsers),
                  const SizedBox(height: 30),
                  _buildLeaderboardList(restUsers),
                  const SizedBox(height: 5),
                  // Consumer<AllUsersProvider>(
                  //   builder: (context, usersProvider, _) {
                  //     List<User> restUsers = usersProvider.users.length > 3 ? usersProvider.users.sublist(3) : [];
                  //     return _buildLeaderboardList(restUsers);
                  //   },
                  // ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(List<User> restUsers) {
    if (restUsers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 32),
        child: Text(
          "No more players yet!",
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFE0E0E0),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        itemCount: restUsers.length,
        physics: const ScrollPhysics(),
        itemExtent: 72,
        cacheExtent: 200,
        shrinkWrap: true,
        addRepaintBoundaries: true,
        itemBuilder: (context, index) {
          final user = restUsers[index];
          //return Text("data $index");
          return LeaderboardListItem(
            key: ValueKey(user.id),
            rank: index + 4,
            name: user.name,
            score: user.totalScore,
            fluttermoji: user.profilePicture ?? '',
          );
        },
      ),
    );
  }
}

class _PodiumSection extends StatelessWidget {
  final List<User?> topUsers;
  const _PodiumSection({required this.topUsers});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 210, 248, 255),
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: -100,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/podium.webp',
              fit: BoxFit.contain,
              height: 250,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 105,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (topUsers[1] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: PodiumAvatar(
                      key: ValueKey(topUsers[1]?.id),
                      fluttermoji: topUsers[1]?.profilePicture ?? '',
                      name: topUsers[1]?.name.split(' ').first ?? '',
                      score: topUsers[1]?.totalScore ?? 0,
                      rank: 2,
                      avatarSize: 34,
                    ),
                  )
                else
                  const SizedBox(width: 10),
                if (topUsers[0] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: PodiumAvatar(
                      key: ValueKey(topUsers[0]?.id),
                      fluttermoji: topUsers[0]?.profilePicture ?? '',
                      name: topUsers[0]?.name.split(' ').first ?? '',
                      score: topUsers[0]?.totalScore ?? 0,
                      rank: 1,
                      avatarSize: 50,
                    ),
                  )
                else
                  const SizedBox(width: 10),
                if (topUsers[2] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: PodiumAvatar(
                      key: ValueKey(topUsers[2]?.id),
                      fluttermoji: topUsers[2]?.profilePicture ?? '',
                      name: topUsers[2]?.name.split(' ').first ?? '',
                      score: topUsers[2]?.totalScore ?? 0,
                      rank: 3,
                      avatarSize: 30,
                    ),
                  )
                else
                  const SizedBox(width: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
