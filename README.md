# L KTV - 高级KTV点歌系统

L KTV是一款现代化的KTV点歌应用，支持多终端同步、视频播放、歌单管理等功能，为用户提供优质的K歌体验。

## 🎯 核心功能

### 1. 基础功能
- **本地曲库浏览**：浏览和搜索本地歌曲库
- **已点歌曲管理**：查看和管理已点歌曲列表
- **歌单管理**：创建、编辑和删除个人歌单
- **收藏功能**：收藏喜欢的歌曲，方便快速访问
- **视频播放**：支持KTV视频播放，带播放/暂停控制
- **音轨切换**：支持多音轨切换，满足不同K歌需求

### 2. 高级功能
- **多终端扫码点歌**：通过二维码快速加入房间
- **实时歌单同步**：多设备间实时同步歌单和播放状态
- **房间管理**：创建和管理KTV房间
- **播放投屏**：支持将视频投放到大屏幕设备

## 🛠️ 技术栈

- **前端框架**：Flutter 3.0+
- **状态管理**：Provider
- **本地存储**：SharedPreferences, SQLite
- **视频播放**：media_kit
- **实时通信**：WebSocket
- **二维码生成**：自定义实现

## 📱 应用架构

### 核心服务
- `MediaPlayerService`：媒体播放服务，处理视频播放和音轨切换
- `RoomService`：房间管理服务，处理房间创建和多终端同步
- `WebSocketService`：WebSocket服务，实现实时通信
- `QRCodeService`：二维码服务，生成房间二维码

### 数据模型
- `Song`：歌曲模型，包含音频和视频信息
- `Playlist`：播放列表模型
- `RoomInfo`：房间信息模型

### 页面结构
- **首页**：应用主界面，展示推荐歌曲和热门歌单
- **点歌页**：歌曲搜索和点歌界面
- **歌单页**：管理个人歌单和已点歌曲
- **收藏页**：查看收藏的歌曲
- **房间管理**：创建和加入KTV房间
- **播放控制**：底部播放控制栏，显示当前播放歌曲和控制按钮

## 🚀 快速开始

### 安装依赖
```bash
flutter pub get
```

### 运行应用
```bash
flutter run
```

## 📋 功能清单

### 已实现功能
- [x] 本地曲库浏览和搜索
- [x] 已点歌曲列表管理
- [x] 歌单创建和管理
- [x] 歌曲收藏功能
- [x] 视频播放和控制
- [x] 音轨切换
- [x] 房间创建和管理
- [x] 二维码生成和扫码加入
- [x] 多终端实时同步
- [x] 本地视频扫描和点歌

### 待实现功能
- [ ] 歌曲评分系统
- [ ] 用户头像和个人资料自定义
- [ ] 更多视频特效
- [ ] 歌词显示和同步

## 🎨 设计风格

应用采用黑白极简艺术摄影风格，搭配金属质感按钮，营造高级感和专业性。界面布局清晰，操作直观，适合各种年龄段用户使用。

## 🔧 开发说明

### 数据库结构
应用使用SQLite数据库存储歌曲信息、播放列表和用户数据。主要表结构包括：
- `songs`：歌曲信息表
- `playlists`：播放列表表
- `playlist_songs`：播放列表歌曲关联表
- `favorites`：收藏歌曲表
- `room_info`：房间信息表

### WebSocket通信协议
应用使用WebSocket实现多终端通信，主要消息类型包括：
- `join_room`：加入房间
- `leave_room`：离开房间
- `playlist_update`：歌单更新
- `add_song`：添加歌曲
- `remove_song`：删除歌曲
- `top_song`：置顶歌曲
- `current_song_update`：当前播放歌曲更新
- `playback_state_update`：播放状态更新

## 📁 项目结构详解

### 1. lib/app/
- **theme.dart**: 应用主题配置文件，定义了应用的颜色方案、字体样式和UI组件主题。包含主色调、次要色调、背景色、文本颜色等常量，以及深色主题的完整配置。

### 2. lib/components/
包含应用中可复用的UI组件。

#### 2.1 lib/components/common/
- **alphabet_index.dart**: 字母索引组件，用于快速定位歌曲或歌手
- **audio_wave.dart**: 音频波形可视化组件
- **infinite_scroll_tags.dart**: 无限滚动标签组件
- **metal_button.dart**: 金属质感按钮组件，符合应用的设计风格
- **status_indicator.dart**: 状态指示器组件
- **waterfall_layout.dart**: 瀑布流布局组件

### 3. lib/core/
应用的核心功能模块。

#### 3.1 lib/core/cast/
投屏相关功能模块。
- **cast_device.dart**: 投屏设备模型
- **cast_manager.dart**: 投屏管理器，负责发现和连接投屏设备
- **cast_service.dart**: 投屏服务接口
- **cast_state.dart**: 投屏状态管理

#### 3.2 lib/core/database/
数据库相关功能。
- **database_migration.dart**: 数据库迁移管理
- **sql_scripts.dart**: SQL脚本定义，包含建表语句等

#### 3.3 lib/core/services/
核心服务类。
- **database_service.dart**: 数据库服务，提供数据持久化功能
- **hdmi_cast_service.dart**: HDMI投屏服务，管理HDMI投屏功能
- **local_music_service.dart**: 本地音乐服务，管理本地音乐文件
- **local_video_scanner_service.dart**: 本地视频扫描服务，扫描和管理本地视频文件
- **media_player_service.dart**: 媒体播放器服务，负责音频和视频的播放控制
- **playlist_service.dart**: 播放列表服务，管理歌单数据
- **qr_code_service.dart**: 二维码服务，生成和扫描二维码
- **room_service.dart**: 房间服务，管理KTV房间的创建、加入和同步
- **sync_service.dart**: 同步服务，实现多终端数据同步
- **websocket_service.dart**: WebSocket服务，实现实时通信

#### 3.4 lib/core/utils/
工具类。
- **pinyin_utils.dart**: 拼音转换工具，用于歌曲和歌手的拼音索引

### 4. lib/models/
数据模型定义。
- **booking.dart**: 预订模型，包含KTV包间预订信息
- **local_song.dart**: 本地歌曲模型，扩展了Song类
- **playlist.dart**: 播放列表模型，表示用户创建的歌曲集合
- **song.dart**: 歌曲模型，定义了歌曲的基本属性和操作方法
- **user.dart**: 用户模型，包含用户信息

### 5. lib/presentation/
展示层组件。

#### 5.1 lib/presentation/widgets/
- **cast_button.dart**: 投屏按钮组件
- **cast_device_list.dart**: 投屏设备列表组件

### 6. lib/providers/
状态管理提供者。
- **cast_provider.dart**: 投屏状态管理，管理应用中的投屏相关状态
- **media_provider.dart**: 媒体播放状态管理
- **playlist_provider.dart**: 播放列表状态管理
- **room_provider.dart**: 房间状态管理

### 7. lib/screens/
应用的各个页面。

#### 7.1 lib/screens/booking/
- **booking_screen.dart**: 预订页面，用于预订KTV包间

#### 7.2 lib/screens/favorite/
- **favorite_screen.dart**: 收藏页面，展示用户收藏的歌曲

#### 7.3 lib/screens/home/
- **home_screen.dart**: 首页，展示推荐歌曲、热门歌单等

#### 7.4 lib/screens/local_video/
- **local_video_scanner_screen.dart**: 本地视频扫描页面，扫描和管理本地视频文件

#### 7.5 lib/screens/playlist/
- **create_playlist_dialog.dart**: 创建播放列表对话框
- **edit_playlist_dialog.dart**: 编辑播放列表对话框
- **playlist_detail_screen.dart**: 播放列表详情页面
- **playlist_screen.dart**: 播放列表页面，展示所有播放列表

#### 7.6 lib/screens/profile/
- **profile_screen.dart**: 用户个人资料页面

#### 7.7 lib/screens/room/
- **create_room_screen.dart**: 创建房间页面
- **join_room_screen.dart**: 加入房间页面

#### 7.8 lib/screens/song/
- **local_song_screen.dart**: 本地歌曲页面
- **song_screen.dart**: 点歌页面，提供歌曲搜索和点歌功能

### 8. lib/widgets/
通用UI组件。
- **hdmi_cast_button.dart**: HDMI投屏按钮组件
- **player_bar.dart**: 播放器控制栏组件
- **song_list_dialog.dart**: 歌曲列表对话框
- **video_player_widget.dart**: 视频播放器组件

### 9. lib/main.dart
应用入口文件，配置了应用的主题、路由和全局状态管理。

## 📄 许可证

MIT License

## 🤝 贡献指南

欢迎提交Issue和Pull Request来改进这个项目！

## 📞 联系方式

如有问题或建议，请通过以下方式联系我们：
- 邮箱：example@ktv-app.com
- GitHub：https://github.com/example/ktv-app

---

感谢使用L KTV应用！🎵🎤🎉