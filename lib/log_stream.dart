import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class TradeLogStream {
  // IMPORTANT: Replace YOUR_IP with your FastAPI server IP
  // Example:
  // Android Emulator → ws://10.0.2.2:8000/ws/trades
  // Same WiFi device → ws://192.168.x.x:8000/ws/trades

  static final channel = WebSocketChannel.connect(
    Uri.parse("ws://locahost:8000/ws/trades"),
  );

  // Stream that provides decoded JSON trade log objects
  static Stream<Map<String, dynamic>> get stream =>
      channel.stream.map((event) => jsonDecode(event));
}
