import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EncryptedImageScreen extends StatefulWidget {
  const EncryptedImageScreen({super.key});

  @override
  State<EncryptedImageScreen> createState() => _EncryptedImageScreenState();
}

class _EncryptedImageScreenState extends State<EncryptedImageScreen> {
  Uint8List? _imageBytes;
  bool _loading = true;

  // 👇 Link từ attachPics log Tuya (có keyId & iv trong URL)
  final String encryptedUrl =
      "https://ty-sg-storage30.oss-ap-southeast-1.aliyuncs.com/b84726-600630071-zkxc90426ce862f78374/unify/1757587815.jpeg?Expires=1757655648&OSSAccessKeyId=LTAI5tE8FjRxz1o6eUUqVeBc&Signature=0HAoKeJI2b4se9kIYgsG%2Bz%2FWc2M%3D@faaf06b9fce34467";
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final result = await EncryptedImageHelper.getDecryptedImage(encryptedUrl);
    if (mounted) {
      setState(() {
        _imageBytes = result;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Encrypted Image Component', style: TextStyle(color: Colors.black, fontSize: 20.sp))),
      body: Center(
        child: Expanded(
          child:
              _loading
                  ? const CircularProgressIndicator()
                  : _imageBytes != null
                  ? Image.memory(_imageBytes!, width: 300.w, height: 350.h, fit: BoxFit.cover)
                  : Text('Không tải được ảnh 😢', style: TextStyle(fontSize: 16.sp, color: Colors.red)),
        ),
      ),
    );
  }
}

class EncryptedImageHelper {
  static const MethodChannel _channel = MethodChannel('tuya_alert_message');

  static Future<Uint8List?> getDecryptedImage(String url) async {
    try {
      final result = await _channel.invokeMethod<Uint8List>('downloadEncryptedImage', {'url': url});
      return result;
    } on PlatformException catch (e) {
      debugPrint('❌ Error: ${e.message}');
      return null;
    }
  }
}
