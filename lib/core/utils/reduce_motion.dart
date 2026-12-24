import 'package:flutter/widgets.dart';

/// Whether the phone asks for less motion. Android and iOS report it in
/// different places, and Flutter only slows its own animations for Android's.
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
