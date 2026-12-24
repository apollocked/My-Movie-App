import 'dart:io';
import 'package:flutter/material.dart';
import 'harness.dart';

void main() => runShots('ar-dark-big', 'ar', ThemeMode.dark, 1.3, const Size(393, 851),
    only: Platform.environment['ONLY']?.split(',').toSet());
