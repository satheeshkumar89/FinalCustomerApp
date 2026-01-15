import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_constants.dart';
import 'storage_service.dart';
import 'dart:async';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  io.Socket? _socket;

  final _orderUpdateController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get orderUpdates =>
      _orderUpdateController.stream;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> initialize() async {
    if (_socket != null) return;

    final token = await StorageService().getAccessToken();

    if (token == null) {
      print('❌ Socket init failed: token missing');
      return;
    }

    _socket = io.io(
      ApiConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .setExtraHeaders({
            'origin': ApiConstants.baseUrl,
          })
          .enableForceNew()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(3000)
          .setTimeout(20000)
          .build(),
    );

    _registerListeners();
    _socket!.connect();
  }

  void _registerListeners() {
    _socket?.onConnect((_) {
      print('✅ Connected to Socket.IO server');
      _joinCustomerRoom();
    });

    _socket?.onDisconnect((reason) {
      print('❌ Disconnected: $reason');
    });

    _socket?.onConnectError((err) {
      print('⚠️ Connection Error: $err');
    });

    _socket?.onError((err) {
      print('🔥 Socket Error: $err');
    });

    _socket?.on('order_update', (data) {
      print('📦 Order Update Received: $data');
      _orderUpdateController.add(Map<String, dynamic>.from(data));
    });

    _socket?.on('room_joined', (data) {
      print('🏠 Joined Room: $data');
    });
  }

  Future<void> _joinCustomerRoom() async {
    final customerId = await StorageService().getCustomerId();

    if (customerId != null) {
      final room = 'customer_$customerId';
      print('👤 Joining room: $room');
      _socket?.emit('request_join', {'room': room});
    } else {
      print('⚠️ Customer ID missing, cannot join room');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void dispose() {
    _orderUpdateController.close();
    disconnect();
  }
}
