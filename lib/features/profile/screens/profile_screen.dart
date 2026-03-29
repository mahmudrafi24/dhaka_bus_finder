import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';
import 'package:local_bus_finder/features/profile/providers/profile_provider.dart';
import 'package:local_bus_finder/features/profile/widgets/history_tile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _pickAndUploadImage(BuildContext context, WidgetRef ref) async {
    AppLogger.button('Camera/avatar icon pressed', screen: 'ProfileScreen');
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked == null) {
      AppLogger.info('Image picker cancelled by user');
      return;
    }
    AppLogger.info('Image picked', data: {'path': picked.path});

    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) {
      AppLogger.warning('Upload skipped: user not authenticated');
      return;
    }

    try {
      AppLogger.firebase('Uploading profile image to Storage', data: {'uid': uid});
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child(uid)
          .child('avatar.jpg');

      await storageRef.putFile(File(picked.path));
      final downloadUrl = await storageRef.getDownloadURL();
      AppLogger.firebase('Profile image uploaded', data: {'uid': uid, 'url': downloadUrl});

      await ref.read(authRepositoryProvider).updateProfileImage(
            uid,
            downloadUrl,
          );

      ref.invalidate(profileProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile image updated'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e, st) {
      AppLogger.error('Profile image upload FAILED', error: e, stackTrace: st);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update image: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    AppLogger.button('Logout pressed', screen: 'ProfileScreen');
    try {
      await ref.read(authRepositoryProvider).signOut();
      AppLogger.nav('Navigating to /login after sign out');
      if (context.mounted) context.go('/login');
    } catch (e) {
      AppLogger.error('Sign out error on screen', error: e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to sign out: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontFamily: 'HindSiliguri',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error loading profile',
            style: AppTextStyles.body.copyWith(color: AppColors.error),
          ),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Not signed in',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onSurfaceMid,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 24),

                // Profile avatar with camera overlay
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.surfaceLight,
                      child: user.profileImage.isNotEmpty
                          ? ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: user.profileImage,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: AppColors.onSurfaceMid,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              size: 50,
                              color: AppColors.onSurfaceMid,
                            ),
                    ),
                    GestureDetector(
                      onTap: () => _pickAndUploadImage(context, ref),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // User name
                Text(
                  user.name,
                  style: AppTextStyles.heading2.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),

                // User email
                Text(
                  user.email,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.onSurfaceMid,
                  ),
                ),
                const SizedBox(height: 32),

                // Edit Profile button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      // Edit profile action (can navigate to edit screen)
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Recent Searches section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Recent Searches',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (user.recentSearches.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No recent searches',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.onSurfaceMid,
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: user.recentSearches.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                      itemBuilder: (context, index) {
                        final search = user.recentSearches[
                            user.recentSearches.length - 1 - index];
                        return HistoryTile(
                          search: search,
                          onTap: () {
                            // Navigate to search results with this query
                          },
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 32),

                // Logout button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () => _signOut(context, ref),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}
