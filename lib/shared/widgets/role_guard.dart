import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/logic/auth_cubit.dart';
import '../../features/auth/logic/auth_state.dart';

class RoleGuard extends StatelessWidget {
  final List<String> roles;
  final Widget child;
  final Widget? fallback;

  const RoleGuard({
    super.key,
    required this.roles,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    if (state is AuthAuthenticated && roles.contains(state.user.rol)) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }
}