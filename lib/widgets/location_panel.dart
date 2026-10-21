import 'package:flutter/material.dart';

import '../services/location_controller.dart';
import '../services/location_service.dart';
import '../localization/location_copy.dart';

class LocationPanel extends StatelessWidget {
  const LocationPanel({required this.controller, super.key});
  final LocationController controller;

  @override
  Widget build(BuildContext context) {
    final status = controller.result.status;
    final position = controller.result.position;
    final settings =
        status == LocationStatus.disabled ||
        status == LocationStatus.deniedForever;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              LocationCopy.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text(LocationCopy.message(status)),
            if (position != null) ...[
              const SizedBox(height: 8),
              Text(LocationCopy.accuracy(position.accuracy)),
            ],
            const SizedBox(height: 12),
            if (status == LocationStatus.loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton(
                onPressed: () async {
                  if (settings) {
                    final opened = await controller.service.openSettings(
                      locationSettings: status == LocationStatus.disabled,
                    );
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(LocationCopy.settingsUnavailable),
                        ),
                      );
                    }
                  } else {
                    await controller.refresh(requestPermission: true);
                  }
                },
                child: Text(
                  settings
                      ? LocationCopy.settings
                      : LocationCopy.action(status),
                ),
              ),
              if (settings)
                TextButton(
                  onPressed: () => controller.refresh(),
                  child: const Text(LocationCopy.checkAgain),
                ),
            ],
            TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text(LocationCopy.privacyTitle),
                  content: const SingleChildScrollView(
                    child: Text(LocationCopy.privacy),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(LocationCopy.close),
                    ),
                  ],
                ),
              ),
              child: const Text(LocationCopy.privacyTitle),
            ),
          ],
        ),
      ),
    );
  }
}
