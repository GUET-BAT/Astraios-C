import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageUtil {
  /// 显示头像的通用方法
  static Widget avatar(String? url, {double radius = 40, Color? borderColor}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: borderColor != null 
          ? Border.all(color: borderColor, width: 2) 
          : null,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.grey[200],
        child: ClipOval(
          child: _loadImage(url, radius * 2, radius * 2, Icons.person),
        ),
      ),
    );
  }

  /// 通用网络图片加载，带缓存和占位
  static Widget network(String? url, {double? width, double? height, BoxFit fit = BoxFit.cover, IconData placeholderIcon = Icons.image}) {
    return _loadImage(url, width, height, placeholderIcon, fit: fit);
  }

  static Widget _loadImage(String? url, double? width, double? height, IconData errorIcon, {BoxFit fit = BoxFit.cover}) {
    if (url == null || url.isEmpty) {
      return Icon(errorIcon, size: width != null ? width * 0.6 : 40, color: Colors.grey[400]);
    }

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Container(
        color: Colors.grey[100],
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[100],
        child: Icon(errorIcon, size: width != null ? width * 0.6 : 40, color: Colors.grey[400]),
      ),
    );
  }
}
