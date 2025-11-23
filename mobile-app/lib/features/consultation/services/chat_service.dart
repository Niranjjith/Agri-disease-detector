import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/constants/app_constants.dart';

class ChatService {
  WebSocketChannel? _channel;

  void connect(String conversationId) {
    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('${AppConstants.wsUrl}/chat/$conversationId'),
      );
    } catch (e) {
      print('Error connecting to chat: $e');
    }
  }

  void sendMessage(String message) {
    _channel?.sink.add(message);
  }

  Stream<dynamic> get messages => _channel?.stream ?? const Stream.empty();

  void disconnect() {
    _channel?.sink.close();
  }
}

