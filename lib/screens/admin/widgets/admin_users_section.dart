import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_text_styles.dart';
import '../../../models/user.dart';
import '../../../providers/admin_provider.dart';

class AdminUsersSection
    extends StatefulWidget {
  final AdminProvider provider;

  final int currentUserId;

  const AdminUsersSection({
    super.key,
    required this.provider,
    required this.currentUserId,
  });

  @override
  State<AdminUsersSection>
      createState() =>
          _AdminUsersSectionState();
}

class _AdminUsersSectionState
    extends State<AdminUsersSection> {
  String _query = '';

  String? _roleFilter;

  @override
  Widget build(BuildContext context) {
    final users =
        widget.provider.users.where(
      (user) {
        final query =
            _query.toLowerCase();

        final matchesSearch =
            query.isEmpty ||
                user.fullName
                    .toLowerCase()
                    .contains(
                      query,
                    ) ||
                user.email
                    .toLowerCase()
                    .contains(
                      query,
                    ) ||
                user.username
                    .toLowerCase()
                    .contains(
                      query,
                    );

        final matchesRole =
            _roleFilter == null ||
                user.role ==
                    _roleFilter;

        return matchesSearch &&
            matchesRole;
      },
    ).toList();

    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(
        28,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Users',
            style:
                AppTextStyles
                    .displayMedium(),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            '${widget.provider.userCount} users',
          ),

          const SizedBox(
            height: 24,
          ),

          TextField(
            onChanged: (value) {
              setState(() {
                _query =
                    value.trim();
              });
            },
            decoration:
                const InputDecoration(
              hintText:
                  'Search name, email or username...',
              prefixIcon:
                  Icon(
                Icons.search,
              ),
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          DropdownButtonFormField<
              String?>(
            initialValue:
                _roleFilter,
            decoration:
                const InputDecoration(
              labelText:
                  'Role',
            ),
            items:
                const [
              DropdownMenuItem<
                  String?>(
                value: null,
                child:
                    Text(
                  'All Roles',
                ),
              ),
              DropdownMenuItem(
                value:
                    'admin',
                child:
                    Text('Admin'),
              ),
              DropdownMenuItem(
                value:
                    'moderator',
                child:
                    Text(
                  'Moderator',
                ),
              ),
              DropdownMenuItem(
                value:
                    'user',
                child:
                    Text('User'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _roleFilter =
                    value;
              });
            },
          ),

          const SizedBox(
            height: 22,
          ),

          ...users.map(
            (user) {
              final current =
                  user.id ==
                      widget
                          .currentUserId;

              return Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 12,
                ),
                child: Container(
                  padding:
                      const EdgeInsets.all(
                    14,
                  ),
                  decoration:
                      BoxDecoration(
                    border:
                        Border.all(
                      color:
                          AppColors
                              .gray200,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: Row(
                    children: [
                      _avatar(
                        user,
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Text(
                              user.fullName,
                              style:
                                  AppTextStyles
                                      .title(),
                            ),

                            Text(
                              user.email,
                              style:
                                  AppTextStyles
                                      .bodySmall(),
                            ),

                            Text(
                              '@${user.username}',
                              style:
                                  AppTextStyles
                                      .bodySmall(),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(
                        width: 150,
                        child:
                            DropdownButtonFormField<
                                String>(
                          initialValue:
                              user.role,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Role',
                          ),
                          items:
                              const [
                            DropdownMenuItem(
                              value:
                                  'admin',
                              child:
                                  Text(
                                'Admin',
                              ),
                            ),
                            DropdownMenuItem(
                              value:
                                  'moderator',
                              child:
                                  Text(
                                'Moderator',
                              ),
                            ),
                            DropdownMenuItem(
                              value:
                                  'user',
                              child:
                                  Text(
                                'User',
                              ),
                            ),
                          ],
                          onChanged:
                              current
                                  ? null
                                  : (role) {
                                      if (role !=
                                          null) {
                                        _changeRole(
                                          user,
                                          role,
                                        );
                                      }
                                    },
                        ),
                      ),

                      const SizedBox(
                        width: 8,
                      ),

                      IconButton(
                        tooltip: current
                            ? 'Cannot delete yourself'
                            : 'Delete user',
                        onPressed:
                            current
                                ? null
                                : () {
                                    _deleteUser(
                                      user,
                                    );
                                  },
                        icon:
                            const Icon(
                          Icons
                              .delete_outline,
                          color:
                              AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _avatar(
    AppUser user,
  ) {
    if (user.image ==
            null ||
        user.image!
            .trim()
            .isEmpty) {
      return CircleAvatar(
        child: Text(
          user.firstName
                  .isEmpty
              ? '?'
              : user.firstName[0]
                  .toUpperCase(),
        ),
      );
    }

    return ClipOval(
      child: SizedBox(
        width: 46,
        height: 46,
        child:
            CachedNetworkImage(
          imageUrl:
              user.image!,
          fit:
              BoxFit.cover,
          errorWidget: (
            context,
            url,
            error,
          ) {
            return Container(
              color:
                  AppColors
                      .gray200,
              child:
                  const Icon(
                Icons.person,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _changeRole(
    AppUser user,
    String role,
  ) async {
    final success =
        await widget.provider
            .updateUserRole(
      user,
      role,
    );

    if (!mounted) {
      return;
    }

    _message(
      success
          ? 'User role updated.'
          : widget.provider
                  .errorMessage ??
              'Update failed.',
    );
  }

  Future<void> _deleteUser(
    AppUser user,
  ) async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (
        dialogContext,
      ) {
        return AlertDialog(
          title:
              const Text(
            'Delete user?',
          ),
          content: Text(
            'Remove ${user.fullName} '
            'from this admin session?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  false,
                );
              },
              child:
                  const Text(
                'Cancel',
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(
                  true,
                );
              },
              child:
                  const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) {
      return;
    }

    final success =
        await widget.provider
            .deleteUser(
      user.id,
    );

    if (!mounted) {
      return;
    }

    _message(
      success
          ? 'User removed.'
          : widget.provider
                  .errorMessage ??
              'Delete failed.',
    );
  }

  void _message(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
              Text(message),
        ),
      );
  }
}