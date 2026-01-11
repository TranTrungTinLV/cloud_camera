import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/home_management/di/di.dart';
import 'package:camera_app/src/features/home_management/presentation/bloc/room_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SceneSetupScreen extends StatefulWidget {
  const SceneSetupScreen({super.key});

  @override
  State<SceneSetupScreen> createState() => _SceneSetupScreenState();
}

class _SceneSetupScreenState extends State<SceneSetupScreen> {
  static const MethodChannel _channel = MethodChannel("tuya_scene");
  static const EventChannel _eventChannel = EventChannel("tuya_scene_event");

  int? _homeId;
  String _status = "";
  String _error = "";
  bool _busy = false;
  int _selectedTab = 0;
  List<Map<String, dynamic>> _scenes = [];

  int _selectedRoomIndex = 0;

  @override
  void initState() {
    super.initState();
    _listenEvents();
    _initializeBlocs();
  }

  // ✅ Khởi tạo và yêu cầu dữ liệu từ RoomBloc đã có sẵn
  Future<void> _initializeBlocs() async {
    try {
      HomeManagementDI.init();
    } catch (_) {
      // nếu đã init rồi thì bỏ qua
    }

    // Đợi context sẵn sàng
    await Future.delayed(Duration.zero);

    if (mounted) {
      // ✅ Sử dụng RoomBloc từ context (global provider từ app.dart)
      final roomBloc = context.read<RoomBloc>();
      if (!roomBloc.isClosed) {
        roomBloc.add(RoomRequested());
      }

      // Yêu cầu lấy homeId từ bloc Tuya
      final tuyaBloc = context.read<TuyaCameraBloc>();
      tuyaBloc.add(const GetCurrentHomeIdEvent());
    }
  }

  void _listenEvents() {
    _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is Map) {
          final e = (event["event"] ?? "").toString();
          setState(() {
            switch (e) {
              case "scene_created":
                _status =
                    "✅ Scene created successfully: ${event['name'] ?? ''} (id=${event['sceneId'] ?? ''}, type=${event['type'] ?? ''})";
                _busy = false;
                _precache();
                break;
              case "scene_create_cancelled":
                _status = '🟨 Scene creation cancelled (${event['type'] ?? ''})';
                _busy = false;
                break;
              case "scene_edit_opened":
                _status = '✏️ Scene edit UI opened: ${event['name'] ?? ''}';
                _busy = false;
                break;
              case "scene_list_cached":
                _status = '📥 Scene list cached: ${event['count'] ?? 0}';
                _busy = false;
                break;
              case "scene_saved":
                _status = '💾 Scene changes saved';
                _precache();
                break;
              case "scene_list_updated":
                _status = '🔄 Scene list updated';
                _precache();
                break;
              case "scene_recommend_deleted":
                _status = '🗑️ Deleted recommend/favorite scene';
                _precache();
                break;
              default:
                _status = '📩 Event: $e';
            }
          });
        }
      },
      onError: (err) {
        setState(() {
          _error = 'EventChannel error: $err';
          _busy = false;
        });
      },
    );
  }

  Future<void> _configure() async {
    if (_homeId == null) {
      setState(() {
        _error = 'No homeId — waiting for TuyaCameraBloc...';
      });
      return;
    }
    try {
      await _channel.invokeMethod("configure", {"homeId": _homeId, "allowNonAdminEdit": true});

      // ✅ Gọi getSceneList thay vì precache
      await _getSceneList();
    } on PlatformException catch (e) {
      setState(() => _error = 'Configure failed: ${e.message}');
    } catch (e) {
      setState(() => _error = 'Unexpected in configure: $e');
    }
  }

  Future<void> _precache() async {
    try {
      final scenes = await _channel.invokeMethod<List<dynamic>>("precacheSceneList");
      setState(() {
        _scenes = scenes?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [];
        _status = 'Loaded ${_scenes.length} scenes';
      });
    } on PlatformException catch (e) {
      setState(() => _error = 'precacheSceneList error: ${e.message}');
    } catch (e) {
      setState(() => _error = 'Unexpected in precache: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _busy = true;
      _error = "";
    });
    try {
      if (mounted) {
        final roomBloc = context.read<RoomBloc>();
        if (!roomBloc.isClosed) {
          roomBloc.add(RoomRequested());
        }
      }
      await _getSceneList();
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _openAddTapToRun() async {
    setState(() {
      _busy = true;
      _error = "";
    });
    try {
      await _channel.invokeMethod("openAddTapToRun");
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _busy) {
          setState(() => _busy = false);
        }
      });
    } on PlatformException catch (e) {
      setState(() {
        _error = 'openAddTapToRun error: ${e.message}';
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Unexpected openAddTapToRun: $e';
        _busy = false;
      });
    }
  }

  Future<void> _openAddAutomation() async {
    setState(() {
      _busy = true;
      _error = "";
    });
    try {
      await _channel.invokeMethod("openAddAutomation");
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _busy) {
          setState(() => _busy = false);
        }
      });
    } on PlatformException catch (e) {
      setState(() {
        _error = 'openAddAutomation error: ${e.message}';
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Unexpected openAddAutomation: $e';
        _busy = false;
      });
    }
  }

  Future<void> _openEditScene(String sceneId) async {
    setState(() {
      _busy = true;
      _error = "";
    });
    try {
      await _channel.invokeMethod("openEditScene", {"sceneId": sceneId});
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _busy) {
          setState(() => _busy = false);
        }
      });
    } on PlatformException catch (e) {
      setState(() {
        _error = 'openEditScene error: ${e.message}';
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Unexpected openEditScene: $e';
        _busy = false;
      });
    }
  }

  List<Map<String, dynamic>> _getFilteredScenes(List<dynamic> rooms) {
    List<Map<String, dynamic>> tabFilteredScenes;
    if (_selectedTab == 0) {
      tabFilteredScenes = _scenes.where((s) => s['type'] == 'tap' || s['type'] == 'manual').toList();
    } else {
      tabFilteredScenes = _scenes.where((s) => s['type'] == 'automation' || s['type'] == 'auto').toList();
    }
    if (rooms.isNotEmpty && _selectedRoomIndex > 0 && _selectedRoomIndex < rooms.length) {
      final selectedRoom = rooms[_selectedRoomIndex] as Map<String, dynamic>;
      final selectedRoomId = selectedRoom['id'];
      return tabFilteredScenes.where((s) => s['roomId'] == selectedRoomId).toList();
    }
    return tabFilteredScenes;
  }

  Future<void> _getSceneList() async {
    setState(() {
      _busy = true;
      _error = "";
    });

    try {
      // Gọi method native để lấy danh sách scenes
      final result = await _channel.invokeMethod('getSceneList');

      if (result != null && result is List) {
        setState(() {
          _scenes = result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _status = 'Loaded ${_scenes.length} scenes';
        });
      }
    } finally {
      setState(() {
        _busy = false;
      });
    }
  }

  Widget _buildEmptyState(S localizations) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.touch_app_outlined, size: 100, color: Colors.grey[400]),
          const SizedBox(height: 24),
          Text(
            _selectedTab == 0
                ? localizations.smart_scene_tap_to_run_description ?? ""
                : localizations.smart_scene_automation_description ?? "",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: 200,
            height: 48,
            child: ElevatedButton(
              onPressed: _selectedTab == 0 ? _openAddTapToRun : _openAddAutomation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 0,
              ),
              child: Text(
                localizations.smart_scene_create_scene,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSceneList(List<dynamic> rooms, S localizations) {
    final filteredScenes = _getFilteredScenes(rooms);
    if (filteredScenes.isEmpty) {
      return _buildEmptyState(localizations);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredScenes.length,
      itemBuilder: (context, index) {
        final scene = filteredScenes[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_selectedTab == 0 ? Icons.touch_app : Icons.auto_awesome, color: const Color(0xFF2196F3)),
            ),
            title: Text(
              scene['name'] ?? 'Scene ${scene['sceneId']}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            subtitle: Text('ID: ${scene['sceneId']}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            trailing: IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _openEditScene(scene['sceneId'].toString()),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    // Khởi tạo status nếu chưa có
    if (_status.isEmpty) {
      _status = localizations.smart_scene_ready ?? "";
    }

    // ✅ Không cần BlocProvider.value vì RoomBloc đã có ở cấp app
    return MultiBlocListener(
      listeners: [
        BlocListener<TuyaCameraBloc, TuyaCameraState>(
          listener: (context, state) {
            if (state is CurrentHomeIdLoaded) {
              debugPrint('✅ Nhận được homeId: ${state.homeId}');
              setState(() {
                _homeId = state.homeId;
              });
              _configure();
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFF0A2540),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A2540),
          elevation: 0,
          title: BlocBuilder<RoomBloc, RoomState>(
            builder: (context, state) {
              if (state is RoomLoaded) {
                return Text(
                  state.home?.name ?? localizations.smart_scene_my_home,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                );
              }
              return Text(
                localizations.smart_scene_my_home,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
              );
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: _selectedTab == 0 ? _openAddTapToRun : _openAddAutomation,
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              color: const Color(0xFF0A2540),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTab == 0 ? Colors.white.withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          localizations.smart_scene_tap_to_run,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: _selectedTab == 0 ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTab == 1 ? Colors.white.withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          localizations.smart_scene_automation,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: _selectedTab == 1 ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<RoomBloc, RoomState>(
              builder: (context, state) {
                if (state is RoomLoaded) {
                  final rooms = [
                    {'id': -1, 'name': localizations.smart_scene_all},
                    ...state.rooms.map((room) => {'id': room.roomId, 'name': room.name}),
                  ];
                  return Container(
                    color: const Color(0xFF0A2540),
                    padding: const EdgeInsets.only(left: 16, bottom: 16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ...rooms.asMap().entries.map((entry) {
                            final index = entry.key;
                            final room = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _buildRoomChip(
                                room['name']?.toString() ?? 'Room ${room['id']}',
                                isSelected: index == _selectedRoomIndex,
                                onTap: () => setState(() => _selectedRoomIndex = index),
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          IconButton(icon: const Icon(Icons.filter_list, color: Colors.white), onPressed: () {}),
                        ],
                      ),
                    ),
                  );
                }
                return Container(
                  color: const Color(0xFF0A2540),
                  padding: const EdgeInsets.only(left: 16, bottom: 16),
                  child: const CircularProgressIndicator(color: Colors.white),
                );
              },
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                ),
                child:
                    _busy
                        ? const Center(child: CircularProgressIndicator())
                        : RefreshIndicator(
                          onRefresh: _refreshData,
                          child: BlocBuilder<RoomBloc, RoomState>(
                            builder: (context, state) {
                              if (state is RoomLoaded) {
                                final rooms = [
                                  {'id': -1, 'name': localizations.smart_scene_all},
                                  ...state.rooms.map((room) => {'id': room.roomId, 'name': room.name}),
                                ];
                                return _buildSceneList(rooms, localizations);
                              }
                              return _buildSceneList([], localizations);
                            },
                          ),
                        ),
              ),
            ),
            // if (_error.isNotEmpty)
            //   Container(
            //     width: double.infinity,
            //     padding: const EdgeInsets.all(12),
            //     color: Colors.red[100],
            //     child: Text('❌ $_error', style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
            //   ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomChip(String label, {bool isSelected = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
      ),
    );
  }
}
