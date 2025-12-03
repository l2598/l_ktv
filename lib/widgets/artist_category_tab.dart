/// 歌手分类标签组件
/// 用于切换歌手分类

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/providers/artist_provider.dart';

/// 歌手分类标签组件
class ArtistCategoryTab extends StatelessWidget {
  /// 分类名称
  final String category;
  
  /// 是否选中
  final bool isSelected;
  
  /// 点击回调
  final VoidCallback onTap;
  
  /// 构造函数
  /// 
  /// @param category 分类名称
  /// @param isSelected 是否选中
  /// @param onTap 点击回调
  const ArtistCategoryTab({
    Key? key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE57373) : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          category,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade300,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// 歌手分类标签栏组件
class ArtistCategoryTabBar extends StatelessWidget {
  /// 构造函数
  const ArtistCategoryTabBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final artistProvider = Provider.of<ArtistProvider>(context);
    final selectedCategory = artistProvider.currentIndexLetter;
    
    // 分类列表
    final categories = ['全部', '热门', '收藏', '#', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 
                        'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade800,
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: categories.map((category) {
            final isSelected = selectedCategory == category;
            return ArtistCategoryTab(
              category: category,
              isSelected: isSelected,
              onTap: () {
                if (category == '全部') {
                  artistProvider.setDetailIndexLetter('');
                } else if (category == '热门') {
                  // 处理热门分类
                } else if (category == '收藏') {
                  // 处理收藏分类
                } else {
                  artistProvider.setDetailIndexLetter(category);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}