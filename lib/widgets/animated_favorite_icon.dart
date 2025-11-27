import 'package:flutter/material.dart';
import 'package:ebook_app/services/favorites_service.dart';
import 'package:ebook_app/services/theme_service.dart';

class AnimatedFavoriteIcon extends StatefulWidget {
  final String lawId;
  final String lawTitle;
  final double? size;
  final VoidCallback? onTap;

  const AnimatedFavoriteIcon({
    super.key,
    required this.lawId,
    required this.lawTitle,
    this.size,
    this.onTap,
  });

  @override
  State<AnimatedFavoriteIcon> createState() => _AnimatedFavoriteIconState();
}

class _AnimatedFavoriteIconState extends State<AnimatedFavoriteIcon>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _colorController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _colorController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    // 🟡 yellow gradient animation
    _colorAnimation = ColorTween(
      begin: AppTheme.favoriteInactive,
      end: AppTheme.favoriteActive,
    ).animate(CurvedAnimation(
      parent: _colorController,
      curve: Curves.easeInOut,
    ));

    _favoritesService.addListener(_onFavoritesChanged);
    _updateColorState();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _colorController.dispose();
    _favoritesService.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) setState(_updateColorState);
  }

  void _updateColorState() {
    if (_favoritesService.isFavorite(widget.lawId)) {
      _colorController.forward();
    } else {
      _colorController.reverse();
    }
  }

  void _handleTap() {
    _scaleController.forward().then((_) => _scaleController.reverse());
    widget.onTap?.call();
    _showSnackBar();
  }

  void _showSnackBar() {
    final isFavorite = _favoritesService.isFavorite(widget.lawId);
    final message = isFavorite
        ? '${widget.lawTitle} removed from favorites'
        : '${widget.lawTitle} added to favorites';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFav = _favoritesService.isFavorite(widget.lawId);

    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _colorAnimation]),
      builder: (context, child) {
        // 🟡 final yellow color (never red)
        final Color iconColor = isFav
            ? (_colorAnimation.value ?? AppTheme.favoriteActive)
            : AppTheme.favoriteInactive;

        return Transform.scale(
          scale: _scaleAnimation.value,
          child: IconButton(
            onPressed: _handleTap,
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: iconColor,
              size: widget.size ?? 24,
            ),
          ),
        );
      },
    );
  }
}
