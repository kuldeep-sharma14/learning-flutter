import 'package:flutter/material.dart';
import '../models/poster_model.dart';

class PosterGridItem extends StatelessWidget {
  final PosterModel poster;
  final VoidCallback onTap;

  const PosterGridItem({super.key, required this.poster, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          poster.imagePath,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
