/// 数据库迁移管理器
/// 负责处理数据库版本升级和迁移操作

import 'package:sqflite/sqflite.dart';
import 'sql_scripts.dart';

class DatabaseMigration {
  /// 执行数据库迁移
  /// [db] 数据库实例
  /// [oldVersion] 旧版本号
  /// [newVersion] 新版本号
  static Future<void> migrate(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion >= newVersion) {
      return;
    }

    try {
      // 开始事务
      await db.transaction((txn) async {
        // 按版本顺序执行迁移脚本
        for (int version = oldVersion + 1; version <= newVersion; version++) {
          final scripts = SqlScripts.getMigrationScripts(version);
          if (scripts.isNotEmpty) {
            print('执行数据库迁移版本 $version: ${scripts.length} 个脚本');
            
            for (final script in scripts) {
              try {
                await txn.execute(script);
              } catch (e) {
                print('执行迁移脚本失败: $script');
                print('错误信息: $e');
                rethrow;
              }
            }
          }
        }
      });

      print('数据库迁移完成: $oldVersion -> $newVersion');
    } catch (e) {
      print('数据库迁移失败: $e');
      rethrow;
    }
  }

  /// 初始化数据库
  /// [db] 数据库实例
  static Future<void> initialize(Database db) async {
    try {
      // 执行所有建表脚本
      final createScripts = SqlScripts.getAllCreateScripts();
      for (final script in createScripts) {
        try {
          await db.execute(script);
        } catch (e) {
          print('执行建表脚本失败: $script');
          print('错误信息: $e');
          rethrow;
        }
      }

      // 插入初始数据
      final initialDataScripts = SqlScripts.getAllInitialDataScripts();
      for (final script in initialDataScripts) {
        try {
          await db.execute(script);
        } catch (e) {
          print('插入初始数据失败: $script');
          print('错误信息: $e');
          // 初始数据插入失败不影响数据库初始化
        }
      }

      print('数据库初始化完成');
    } catch (e) {
      print('数据库初始化失败: $e');
      rethrow;
    }
  }

  /// 清理数据库
  /// [db] 数据库实例
  static Future<void> cleanup(Database db) async {
    try {
      // 获取所有表名
      final tables = [
        SqlScripts.tableSongs,
        SqlScripts.tableSyncStatus,
        SqlScripts.tablePlayHistory,
        SqlScripts.tablePlaylists,
        SqlScripts.tablePlaylistSongs,
        SqlScripts.tableSettings,
        SqlScripts.tableSingers,
        SqlScripts.tableAlbums,
        SqlScripts.tableLyrics,
      ];

      // 删除所有表
      await db.transaction((txn) async {
        for (final table in tables) {
          try {
            await txn.execute('DROP TABLE IF EXISTS $table');
          } catch (e) {
            print('删除表 $table 失败: $e');
          }
        }
      });

      print('数据库清理完成');
    } catch (e) {
      print('数据库清理失败: $e');
      rethrow;
    }
  }

  /// 优化数据库
  /// [db] 数据库实例
  static Future<void> optimize(Database db) async {
    try {
      // VACUUM 命令可以优化数据库空间
      await db.execute('VACUUM');
      print('数据库优化完成');
    } catch (e) {
      print('数据库优化失败: $e');
    }
  }

  /// 获取数据库信息
  /// [db] 数据库实例
  static Future<Map<String, dynamic>> getDatabaseInfo(Database db) async {
    try {
      final result = <String, dynamic>{};

      // 获取表信息
      final tables = [
        SqlScripts.tableSongs,
        SqlScripts.tableSyncStatus,
        SqlScripts.tablePlayHistory,
        SqlScripts.tablePlaylists,
        SqlScripts.tablePlaylistSongs,
        SqlScripts.tableSettings,
        SqlScripts.tableSingers,
        SqlScripts.tableAlbums,
        SqlScripts.tableLyrics,
      ];

      final tableInfo = <String, int>{};
      for (final table in tables) {
        final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $table'),
        );
        tableInfo[table] = count ?? 0;
      }
      result['tableCounts'] = tableInfo;

      // 获取数据库版本
      final version = await db.getVersion();
      result['version'] = version;

      // 获取最后同步状态
      final syncStatus = await db.query(
        SqlScripts.tableSyncStatus,
        orderBy: 'last_sync_time DESC',
        limit: 1,
      );
      if (syncStatus.isNotEmpty) {
        result['lastSync'] = syncStatus.first;
      }

      return result;
    } catch (e) {
      print('获取数据库信息失败: $e');
      return {'error': e.toString()};
    }
  }
}