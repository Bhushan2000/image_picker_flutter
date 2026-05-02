import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class ImagePicker extends StatelessWidget {
  const ImagePicker({super.key});

  Future<void> _handlePermissionStatus(Permission permission, PermissionStatus status, BuildContext context) async {
    if (status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${permission.toString().split('.').last} granted')),
      );
    } else if (status.isPermanentlyDenied) {
      // Show a dialog explaining why we need the permission and then open settings
      _showSettingsDialog(context, permission);
    } else if (status.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${permission.toString().split('.').last} denied')),
      );
    }
  }

  void _showSettingsDialog(BuildContext context, Permission permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: Text(
          'The ${permission.toString().split('.').last} permission is permanently denied. Please enable it in the app settings to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestSinglePermission(Permission permission, BuildContext context) async {
    final status = await permission.request();
    await _handlePermissionStatus(permission, status, context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permission Handler'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _requestSinglePermission(Permission.camera, context),
              child: const Text('Request Camera Permission'),
            ),
            ElevatedButton(
              onPressed: () => _requestSinglePermission(Permission.photos, context),
              child: const Text('Request Gallery Permission'),
            ),
            ElevatedButton(
              onPressed: () => _requestSinglePermission(Permission.location, context),
              child: const Text('Request Location Permission'),
            ),
            ElevatedButton(
              onPressed: () => _requestSinglePermission(Permission.microphone, context),
              child: const Text('Request Microphone Permission'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                Map<Permission, PermissionStatus> statuses = await [
                  Permission.camera,
                  Permission.photos,
                  Permission.location,
                  Permission.microphone,
                ].request();

                bool anyPermanentlyDenied = statuses.values.any((status) => status.isPermanentlyDenied);
                
                if (anyPermanentlyDenied) {
                  _showSettingsDialog(context, Permission.unknown); // Generic message
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Permissions updated')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
              child: const Text('Request All Permissions'),
            ),
          ],
        ),
      ),
    );
  }
}
