import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final dynamic user;
  final double radius;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 20,
    required this.backgroundColor,
    required this.textColor,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final String email = user?.email ?? 'usuario@email.com';
    String initials = '';
    
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      final parts = user.displayName!.split(' ');
      initials = parts.length > 1
          ? (parts[0][0] + parts[1][0]).toUpperCase()
          : parts[0][0].toUpperCase();
    } else {
      initials = email.substring(0, 2).toUpperCase();
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      child: Text(
        initials,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
