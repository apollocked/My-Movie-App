import 'dart:io';
import 'package:flutter/material.dart';
import 'harness.dart';

void main() => runShots('en-light', 'en', ThemeMode.light, 1.0, const Size(360, 740),
    only: Platform.environment['ONLY']?.split(',').toSet());
