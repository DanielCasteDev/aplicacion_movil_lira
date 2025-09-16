import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/connectivity_service.dart';

class ConnectionStatusWidget extends StatelessWidget {
  final double size;
  final bool showText;

  const ConnectionStatusWidget({
    super.key,
    this.size = 16,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityService>(
      builder: (context, connectivityService, child) {
        final isOnline = connectivityService.isOnline;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOnline ? Colors.green : Colors.red,
              ),
              child: Icon(
                isOnline ? Icons.wifi : Icons.wifi_off,
                size: size * 0.6,
                color: Colors.white,
              ),
            ),
            if (showText) ...[
              SizedBox(width: 8),
              Text(
                isOnline ? 'En línea' : 'Sin conexión',
                style: TextStyle(
                  fontSize: 12,
                  color: isOnline ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

