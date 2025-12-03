import 'package:flutter/material.dart';
import 'package:l_ktv/models/artist.dart';

class ArtistListItem extends StatelessWidget {
  final Artist artist;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final bool showFavoriteButton;
  final bool isSelected;

  const ArtistListItem({
    Key? key,
    required this.artist,
    this.onTap,
    this.onFavoriteTap,
    this.showFavoriteButton = true,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black12 : Colors.transparent,
        ),
        margin: const EdgeInsets.only(bottom: 0.5),
        child: Row(
          children: [
            // 歌手头像
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: artist.avatar != null && artist.avatar!.isNotEmpty
                  ? Image.network(
                      artist.avatar!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: 60,
                          height: 60,
                          color: Colors.black26,
                          child: const Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.white54,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 60,
                          height: 60,
                          color: Colors.black26,
                          child: const Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.white54,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: Colors.black26,
                      child: const Icon(
                        Icons.person,
                        size: 30,
                        color: Colors.white54,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            // 歌手信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    artist.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    artist.nationality ?? '未知国籍',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (artist.debutYear != null)
                    const SizedBox(height: 2),
                  if (artist.debutYear != null)
                    Text(
                      '${artist.debutYear}年出道',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            // 收藏按钮
            if (showFavoriteButton)
              GestureDetector(
                onTap: onFavoriteTap,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    artist.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 24,
                    color: artist.isFavorite
                        ? Colors.red
                        : Colors.black45,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}