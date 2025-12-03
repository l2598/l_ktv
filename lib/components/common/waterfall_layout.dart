import 'package:flutter/material.dart';

class WaterfallItem {
  final String id;
  final String title;
  final String imageUrl;
  final double aspectRatio;

  WaterfallItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.aspectRatio = 1.0,
  });
}

class WaterfallLayout extends StatelessWidget {
  final List<WaterfallItem> items;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final EdgeInsetsGeometry padding;
  final bool grayscale;
  final Duration transitionDuration;

  const WaterfallLayout({
    Key? key,
    required this.items,
    this.crossAxisCount = 4,
    this.mainAxisSpacing = 4,
    this.crossAxisSpacing = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.grayscale = true,
    this.transitionDuration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: 0.8,
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return WaterfallItemWidget(
            item: item,
            grayscale: grayscale,
            transitionDuration: transitionDuration,
          );
        },
      ),
    );
  }
}

class WaterfallItemWidget extends StatelessWidget {
  final WaterfallItem item;
  final bool grayscale;
  final Duration transitionDuration;

  const WaterfallItemWidget({
    Key? key,
    required this.item,
    this.grayscale = true,
    this.transitionDuration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Stack(
          children: [
            // Image with grayscale filter
            Positioned.fill(
              child: Hero(
                tag: 'waterfall-item-${item.id}',
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.transparent,
                    BlendMode.color,
                  ),
                  child: Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: const Color(0xFF2A2A2A),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Colors.grey[700],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Grayscale filter overlay
            if (grayscale)
              Positioned.fill(
                child: ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.2989, 0.5870, 0.1140, 0, 0,
                    0.2989, 0.5870, 0.1140, 0, 0,
                    0.2989, 0.5870, 0.1140, 0, 0,
                    0, 0, 0, 1, 0,
                  ]),
                  child: Container(
                    color: Colors.transparent,
                  ),
                ),
              ),
            // Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0xFF0A0A0A),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.7, 1.0],
                  ),
                ),
              ),
            ),
            // Title
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              // padding: const EdgeInsets.all(12),
              child: Text(
                item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
