import 'package:flutter/material.dart';

class ArtistSearchBar extends StatelessWidget {
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;
  final VoidCallback onFocusChanged;

  const ArtistSearchBar({
    Key? key,
    required this.query,
    required this.onQueryChanged,
    required this.onClear,
    required this.onFocusChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Focus(
        onFocusChange: (hasFocus) {
          if (hasFocus) {
            onFocusChanged();
          }
        },
        child: TextField(
          decoration: InputDecoration(
            hintText: '搜索歌手',
            hintStyle: const TextStyle(
              fontSize: 14,
              color: Colors.black38,
            ),
            prefixIcon: const Icon(
              Icons.search,
              size: 20,
              color: Colors.black38,
            ),
            suffixIcon: query.isNotEmpty
                ? GestureDetector(
                    onTap: onClear,
                    behavior: HitTestBehavior.opaque,
                    child: const Icon(
                      Icons.clear,
                      size: 20,
                      color: Colors.black38,
                    ),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.black12,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black,
          ),
          onChanged: onQueryChanged,
          textInputAction: TextInputAction.search,
          autofocus: false,
        ),
      ),
    );
  }
}