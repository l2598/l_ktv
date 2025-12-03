import 'package:flutter/material.dart';

class InfiniteScrollTags extends StatefulWidget {
  final List<String> tags;
  final Axis direction;
  final Duration duration;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry itemPadding;
  final double itemSpacing;
  final TextStyle textStyle;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;

  const InfiniteScrollTags({
    Key? key,
    required this.tags,
    this.direction = Axis.horizontal,
    this.duration = const Duration(seconds: 30),
    this.padding = const EdgeInsets.symmetric(vertical: 16),
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.itemSpacing = 16,
    this.textStyle = const TextStyle(
      color: Color(0xFFCCCCCC),
      fontSize: 14,
    ),
    this.borderColor = const Color(0xFF444444),
    this.borderWidth = 1.0,
    this.borderRadius = 16,
  }) : super(key: key);

  @override
  _InfiniteScrollTagsState createState() => _InfiniteScrollTagsState();
}

class _InfiniteScrollTagsState extends State<InfiniteScrollTags>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();

    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: widget.direction == Axis.horizontal
          ? const Offset(-0.5, 0)
          : const Offset(0, -0.5),
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.padding,
      child: Stack(
        children: [
          // Gradient masks
          if (widget.direction == Axis.horizontal)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 24,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF0A0A0A),
                      Colors.transparent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
          if (widget.direction == Axis.horizontal)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 24,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0xFF0A0A0A),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),

          // Animated tags
          SlideTransition(
            position: _animation,
            child: SingleChildScrollView(
              scrollDirection: widget.direction,
              physics: const NeverScrollableScrollPhysics(),
              child: widget.direction == Axis.horizontal
                  ? Row(
                      children: _buildTagItems(),
                    )
                  : Column(
                      children: _buildTagItems(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTagItems() {
    final items = <Widget>[];
    // Add original tags
    for (var i = 0; i < widget.tags.length; i++) {
      items.add(_buildTagItem(widget.tags[i]));
      if (i != widget.tags.length - 1) {
        items.add(SizedBox(
          width: widget.direction == Axis.horizontal ? widget.itemSpacing : 0,
          height: widget.direction == Axis.vertical ? widget.itemSpacing : 0,
        ));
      }
    }
    // Add duplicate tags for seamless loop
    for (var i = 0; i < widget.tags.length; i++) {
      items.add(_buildTagItem(widget.tags[i]));
      if (i != widget.tags.length - 1) {
        items.add(SizedBox(
          width: widget.direction == Axis.horizontal ? widget.itemSpacing : 0,
          height: widget.direction == Axis.vertical ? widget.itemSpacing : 0,
        ));
      }
    }
    return items;
  }

  Widget _buildTagItem(String tag) {
    return Container(
      padding: widget.itemPadding,
      decoration: BoxDecoration(
        border: Border.all(
          color: widget.borderColor,
          width: widget.borderWidth,
        ),
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      child: Text(
        tag,
        style: widget.textStyle,
      ),
    );
  }
}
