import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/common/widgets/animated_button.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/connectivity_cubit/connectivity_cubit.dart';

class NoInternetRetrySection extends StatelessWidget {
  const NoInternetRetrySection({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedButton(
      text: t.connectivity.retry,
      onPressed: () {
        context.read<ConnectivityCubit>().checkConnectivity();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.connectivity.check_connection),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      icon: Icons.refresh_rounded,
      borderRadius: 14,
    );
  }
}
