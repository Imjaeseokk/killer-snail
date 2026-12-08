import 'package:flutter/material.dart';

/// The complete policy is bundled so it remains available without a network,
/// location permission, or an advertising-consent form.
class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  String _language = 'en';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Privacy policy'),
      actions: [
        DropdownButton<String>(
          value: _language,
          onChanged: (value) {
            if (value != null) setState(() => _language = value);
          },
          items: const [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'ko', child: Text('한국어')),
          ],
        ),
        const SizedBox(width: 16),
      ],
    ),
    body: FutureBuilder<String>(
      future: DefaultAssetBundle.of(context)
          .loadString('assets/legal/privacy_policy_$_language.txt'),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: SelectableText(
              'The policy could not be loaded. Contact '
              'kakaokokoa9971@gmail.com or visit '
              'https://imjaeseokk.github.io/killer-snail/privacy/.',
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SelectableText(
                snapshot.data!,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        );
      },
    ),
  );
}
