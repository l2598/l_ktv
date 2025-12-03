import 'package:flutter/material.dart';

class AlphabetIndex extends StatelessWidget {
  final List<String> letters;
  final String currentLetter;
  final ValueChanged<String> onLetterTap;
  final bool showHeader;
  final double letterSize;
  final Color activeColor;
  final Color inactiveColor;

  const AlphabetIndex({
    Key? key,
    required this.letters,
    required this.currentLetter,
    required this.onLetterTap,
    this.showHeader = true,
    this.letterSize = 14,
    this.activeColor = Colors.red,
    this.inactiveColor = Colors.black45,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showHeader)
            const SizedBox(height: 40), // 为顶部留出空间
          ...letters.map((letter) {
            final isActive = currentLetter == letter;
            return GestureDetector(
              onTap: () => onLetterTap(letter),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 30,
                height: 20,
                alignment: Alignment.center,
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: letterSize,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? activeColor : inactiveColor,
                  ),
                ),
              ),
            );
          }).toList(),
          if (showHeader)
            const SizedBox(height: 40), // 为底部留出空间
        ],
      ),
    );
  }
}

// 用于生成26个字母的工具方法
List<String> generateAlphabetLetters() {
  final List<String> letters = [];
  for (int i = 65; i <= 90; i++) {
    letters.add(String.fromCharCode(i));
  }
  return letters;
}

// 包含特殊字符的字母列表（用于歌手列表）
List<String> generateArtistIndexLetters() {
  return ['#', ...generateAlphabetLetters()];
}