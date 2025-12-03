import 'package:flutter/material.dart';

class AlphabetIndex extends StatelessWidget {
  final List<String> letters;
  final String? selectedLetter;
  final Function(String) onLetterTap;
  final double height;

  const AlphabetIndex({
    Key? key,
    required this.letters,
    required this.onLetterTap,
    this.selectedLetter,
    this.height = 400,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: 24,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: letters.map((letter) {
          final isSelected = selectedLetter == letter;
          return GestureDetector(
            onTap: () => onLetterTap(letter),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: isSelected ? 16 : 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : const Color(0xFF999999),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class AlphabetHeader extends StatelessWidget {
  final String letter;

  const AlphabetHeader({Key? key, required this.letter}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF1A1A1A),
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}