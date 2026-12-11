import 'package:flutter/material.dart';
import 'package:sign_in/utils/theme_controller.dart';

const Color kBlue = Color(0xFF0B3BD9);
const Color kDarkBlue = Color(0xFF06208F);
const Color kBg = Color(0xFFF4F7FF);
const Color kText = Color(0xFF0A1440);
const Color kSoft = Color(0xFFEAF0FF);

Color get cBg => isDarkMode ? const Color(0xFF0E1224) : kBg;
Color get cText => isDarkMode ? const Color(0xFFE8ECFF) : kText;
Color get cSoft => isDarkMode ? const Color(0xFF1B2242) : kSoft;
Color get cCard => isDarkMode ? const Color(0xFF161C36) : Colors.white;
Color get cMuted => isDarkMode ? Colors.white60 : Colors.grey.shade600;