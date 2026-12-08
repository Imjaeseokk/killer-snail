import 'package:flutter/material.dart';

Future<bool> confirmRewardedDefense(
  BuildContext context, {
  required String label,
  required String disclosure,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$label · Rewarded ad'),
        content: SingleChildScrollView(child: Text(disclosure)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('WATCH AD'),
          ),
        ],
      ),
    ) ??
    false;
