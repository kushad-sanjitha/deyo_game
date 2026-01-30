import 'dart:io';
import 'dart:typed_data';

import 'package:deyo_mobile/common/widgets/custom_text_field.dart';
import 'package:deyo_mobile/common/widgets/error_dialog.dart';
import 'package:deyo_mobile/common/widgets/loading_dialog.dart';
import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:deyo_mobile/common/widgets/secondary_button.dart';
import 'package:deyo_mobile/common/widgets/success_dialog.dart'
    show SuccessDialog;
import 'package:deyo_mobile/constants/utils.dart';
import 'package:deyo_mobile/deyo_app.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermoji.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  late final ValueNotifier<bool> _isChangedNotifier = ValueNotifier(false);

  late String _initialEmail;
  late String _initialName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserProvider>().user;
      print("user.email ${user.email}");
      _emailController.text = user.email;
      _nameController.text = user.name;
      _initialEmail = user.email;
      _initialName = user.name;

      _emailController.addListener(_updateIsChanged);
      _nameController.addListener(_updateIsChanged);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _isChangedNotifier.dispose();
    super.dispose();
  }

  void _updateIsChanged() {
    final changed = _emailController.text != _initialEmail ||
        _nameController.text != _initialName;
    _isChangedNotifier.value = changed;
  }

  Future<void> _showLoadingDialog(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoadingDialog(),
    );
  }

  Future<void> _showSuccessDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => SuccessDialog(message: message),
    );
  }

  Future<void> _showErrorDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ErrorDialog(message: message),
    );
  }

  Future<void> _showAvatarCustomizerSheet(BuildContext context) async {
    final originalAvatar = await FluttermojiFunctions().encodeMySVGtoString();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Customize Your Avatar",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              FluttermojiCircleAvatar(radius: 50),
              const SizedBox(height: 12),
              SizedBox(
                height: 400,
                child: FluttermojiCustomizer(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: "Cancel",
                      borderColor: const Color.fromARGB(255, 214, 214, 214),
                      textColor: const Color(0xFF496EFD),
                      onPressed: () async {
                        await FluttermojiFunctions()
                            .decodeFluttermojifromString(originalAvatar);
                        Navigator.of(context).pop(false);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: PrimaryButton(
                      key: const ValueKey("primary"),
                      fontSize: 13,
                      label: "Save",
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ).then((saved) async {
      if (saved == true && context.mounted) {
        _showLoadingDialog(context);
        try {
          final encodedString =
              await FluttermojiFunctions().encodeMySVGtoString();
          final decodeString = await FluttermojiFunctions()
              .decodeFluttermojifromString(encodedString);

          Uint8List? im = await svgToPng(decodeString);

          if (im != null && context.mounted) {
            final user = context.read<UserProvider>();
            final tempDir = await getTemporaryDirectory();
            final pngFile = File('${tempDir.path}/${user.user.id}avatar.png');
            await pngFile.writeAsBytes(im);

            await user
                .updateUserProfile({'fluttermoji': encodedString}, pngFile);

            if (context.mounted) {
              Navigator.of(context).pop(); // Close loading dialog
              _showSuccessDialog(context, 'Avatar updated successfully');
            }
          } else {
            throw Exception('Failed to convert SVG to PNG');
          }
        } catch (e) {
          if (context.mounted) {
            Navigator.of(context).pop(); // Close loading dialog
            _showErrorDialog(
                context, 'Failed to update avatar: ${e.toString()}');
          }
        }
      } else if (context.mounted) {
        _showErrorDialog(context, 'Avatar changes cancelled');
      }
    });
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Profile',
        style: TextStyle(
          color: Colors.black,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0.0,
      centerTitle: true,
    );
  }

  Widget _buildAvatarSection(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue, width: 3),
            ),
            padding: const EdgeInsets.all(4),
            child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white,
                  child: ClipOval(child: FluttermojiCircleAvatar()),
                ),
            
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _showAvatarCustomizerSheet(context),
            child: const Text(
              "CHANGE AVATAR",
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Name',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        CustomTextField(
          hintText: 'Name',
          color: '0xFFF7F7F7',
          controller: _nameController,
          validator: (value) {
            final currentValue = value ?? _nameController.text;

            if ((currentValue.isEmpty) && _nameController.text.isEmpty) {
              return 'Name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 26),
        const Text(
          'Email',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        CustomTextField(
          hintText: 'Email',
          color: '0xFFF7F7F7',
          controller: _emailController,
          validator: (value) {
            final currentValue = value ?? _emailController.text;

            print(currentValue);

            if (currentValue.isEmpty) {
              return 'Email is required';
            }
            if (!currentValue.contains('@')) {
              return 'Enter a valid email';
            }
            return null;
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              globalNavigatorKey.currentState
                  ?.pushNamed(AppRoutes.changePassword);
            },
            child: const Text(
              'Change Password',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(UserProvider userProvider) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isChangedNotifier,
      builder: (context, isChanged, _) {
        return Row(
          children: [
            Expanded(
              child: isChanged
                  ? PrimaryButton(
                      key: const ValueKey("primary"),
                      fontSize: 16,
                      label: "Save",
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          _showLoadingDialog(context);
                          await userProvider.updateUserProfile({
                            'name': _nameController.text,
                            'email': _emailController.text,
                          }, null);

                          Navigator.of(context).pop();

                          _showSuccessDialog(
                              context, 'Profile updated successfully');
                        }
                      },
                    )
                  : SecondaryButton(
                      key: const ValueKey("secondary"),
                      label: "SAVE",
                      backgroundColor: const Color.fromARGB(
                        255,
                        217,
                        217,
                        217,
                      ),
                      borderColor: const Color.fromARGB(56, 255, 255, 255),
                      textColor: const Color.fromARGB(255, 155, 155, 155),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No changes to save')),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildAvatarSection(context),
                          const SizedBox(height: 20),
                          _buildTextFieldSection(),
                        ],
                      ),
                    ),
                  ),
                  _buildSaveButton(userProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
