import 'dart:io';
import 'package:flutter/material.dart';
import 'harness.dart';

void main() => runShots('ku-dark', 'ku', ThemeMode.dark, 1.0, const Size(412, 915),
    only: Platform.environment['ONLY']?.split(',').toSet());
