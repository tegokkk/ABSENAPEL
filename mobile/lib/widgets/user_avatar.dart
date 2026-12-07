import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../app/theme.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? profilePicture;
  final double size;
  final double borderRadius;
  final bool isCircle;
  final Color? borderColor;
  final double borderWidth;

  const UserAvatar({
    super.key,
    required this.name,
    this.profilePicture,
    this.size = 44.0,
    this.borderRadius = 14.0,
    this.isCircle = false,
    this.borderColor,
    this.borderWidth = 0,
  });

  Uint8List? _decodeBase64Image(String? dataUrl) {
    if (dataUrl == null || dataUrl.isEmpty) return null;
    try {
      final clean = dataUrl.contains(',') ? dataUrl.split(',').last : dataUrl;
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeBase64Image(profilePicture);
    final initial = (name.isNotEmpty ? name[0] : 'M').toUpperCase();

    final Decoration decoration = BoxDecoration(
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      gradient: bytes == null
          ? const LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryNavy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      border: borderColor != null && borderWidth > 0
          ? Border.all(color: borderColor!, width: borderWidth)
          : null,
    );

    return Container(
      width: size,
      height: size,
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: bytes != null
          ? Image.memory(
              bytes,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, _, _) => _buildInitial(initial),
            )
          : _buildInitial(initial),
    );
  }

  Widget _buildInitial(String initial) {
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
