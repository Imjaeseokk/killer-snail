import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../config/ad_config.dart';
import '../../localization/app_copy.dart';
import '../../models/geo_point.dart';
import '../../repositories/snail_repository.dart';
import '../../services/game_controller.dart';
import '../../services/ad_service.dart';
import '../../services/location_controller.dart';
import '../../services/location_service.dart';
import '../../services/storage_service.dart';
import '../../utils/time_utils.dart';
import '../../widgets/defense_button.dart';
import '../../widgets/location_panel.dart';
import '../../widgets/pursuit_panel.dart';
import '../../widgets/snail_status.dart';
import '../../widgets/rewarded_defense_confirmation.dart';
import '../map/map_screen.dart';
import '../privacy/privacy_policy_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    this.locationService,
    this.repository,
    this.adService,
    this.enableSnailAnimation = true,
    super.key,
  });
  final LocationService? locationService;
  final SnailRepository? repository;
  final AdService? adService;
  final bool enableSnailAnimation;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final LocationController controller;
  late final GameController game;
  late final AdService ads;
  Timer? _ticker;
  bool _adInProgress = false;
  bool _adSetupComplete = false;
  bool _adsReady = false;
  bool _privacyOptionsRequired = false;

  @override
  void initState() {
    super.initState();
    game = GameController(
      widget.repository ?? SnailRepository(FileStorageService()),
    );
    ads = widget.adService ?? AdService();
    unawaited(_initializeAds());
    controller = LocationController(
      widget.locationService ?? DeviceLocationService(),
      beforeLocate: game.restore,
      afterLocate: (result) async {
        if (result.position != null) {
          await game.target(
            GeoPoint(result.position!.latitude, result.position!.longitude),
          );
        }
      },
    );
    WidgetsBinding.instance.addObserver(this);
    controller.refresh();
    _startTicker();
  }

  Future<void> _initializeAds() async {
    final ready = await ads.initialize();
    if (!mounted) return;
    setState(() {
      _adSetupComplete = true;
      _adsReady = ready;
      _privacyOptionsRequired = ads.privacyOptionsRequired;
    });
    if (!ready) return;
    unawaited(ads.preload(AdConfig.freezeRewardedUnitId));
    unawaited(ads.preload(AdConfig.knockbackRewardedUnitId));
    unawaited(ads.preload(AdConfig.teleportRewardedUnitId));
  }

  Future<void> _showPrivacyOptions() async {
    final shown = await ads.showPrivacyOptions();
    if (!mounted) return;
    setState(() {
      _privacyOptionsRequired = ads.privacyOptionsRequired;
      _adsReady = ads.ready;
    });
    if (_adsReady) {
      unawaited(ads.preload(AdConfig.freezeRewardedUnitId));
      unawaited(ads.preload(AdConfig.knockbackRewardedUnitId));
      unawaited(ads.preload(AdConfig.teleportRewardedUnitId));
    }
    if (!shown) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Privacy options are unavailable.')),
      );
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _defense(Future<void> Function() action, String label) async {
    await action();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$label activated.')));
  }

  Future<void> _rewardedDefense({
    required String adUnitId,
    required Future<void> Function() action,
    required String label,
    required String disclosure,
  }) async {
    if (_adInProgress) return;
    setState(() => _adInProgress = true);
    try {
      final accepted = await confirmRewardedDefense(
        context,
        label: label,
        disclosure: disclosure,
      );
      if (!accepted || !mounted) return;
      final earned = await ads.showRewarded(adUnitId);
      if (!mounted) return;
      if (!earned) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ad unavailable or not completed. No action used.'),
          ),
        );
        return;
      }
      await _defense(action, label);
    } finally {
      if (mounted) setState(() => _adInProgress = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.refresh();
      _startTicker();
    } else {
      _ticker?.cancel();
      if (state == AppLifecycleState.paused) {
        game.checkpoint();
      }
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    ads.dispose();
    game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppCopy.appName,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.4,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                ListenableBuilder(
                  listenable: game,
                  builder: (context, _) => SnailStatus(
                    frozen: game.isFrozen,
                    freezeRemaining: game.freezeRemaining,
                    animate: widget.enableSnailAnimation,
                  ),
                ),
                const SizedBox(height: 28),
                ListenableBuilder(
                  listenable: game,
                  builder: (context, _) => PursuitPanel(game: game),
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: game,
                  builder: (context, _) => game.current == null
                      ? const SizedBox(
                          height: 190,
                          child: Center(
                            child: Text('Map appears after location is ready.'),
                          ),
                        )
                      : PursuitMapPreview(
                          game: game,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MapScreen(game: game),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) =>
                      LocationPanel(controller: controller),
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: game,
                  builder: (context, _) => Row(
                    children: [
                      Expanded(
                        child: DefenseButton(
                          icon: Icons.ac_unit,
                          label: game.isFrozen
                              ? AppCopy.extendFreeze
                              : AppCopy.freeze,
                          description: game.isFrozen
                              ? 'Add 10 minutes · ${TimeUtils.duration(game.freezeRemaining)} left'
                              : AppCopy.freezeDescription,
                          onPressed:
                              game.current == null ||
                                  _adInProgress ||
                                  !_adsReady
                              ? null
                              : () => _rewardedDefense(
                                  adUnitId: AdConfig.freezeRewardedUnitId,
                                  action: game.freeze,
                                  label: AppCopy.freeze,
                                  disclosure: AppCopy.freezeAdDisclosure,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DefenseButton(
                          icon: Icons.keyboard_double_arrow_left,
                          label: AppCopy.knockback,
                          description: AppCopy.knockbackDescription,
                          onPressed:
                              game.current == null ||
                                  _adInProgress ||
                                  !_adsReady
                              ? null
                              : () => _rewardedDefense(
                                  adUnitId: AdConfig.knockbackRewardedUnitId,
                                  action: game.knockback,
                                  label: AppCopy.knockback,
                                  disclosure: AppCopy.knockbackAdDisclosure,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: game,
                  builder: (context, _) => DefenseButton(
                    icon: Icons.cyclone,
                    label: AppCopy.teleport,
                    description: AppCopy.teleportDescription,
                    horizontal: true,
                    onPressed:
                        game.current == null || _adInProgress || !_adsReady
                        ? null
                        : () => _rewardedDefense(
                            adUnitId: AdConfig.teleportRewardedUnitId,
                            action: game.teleport,
                            label: AppCopy.teleport,
                            disclosure: AppCopy.teleportAdDisclosure,
                          ),
                  ),
                ),
                if (_adSetupComplete && !_adsReady) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _initializeAds,
                    child: const Text('RETRY ADS'),
                  ),
                ],
                if (_privacyOptionsRequired) ...[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: _showPrivacyOptions,
                    child: const Text('PRIVACY OPTIONS'),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  ),
                  child: const Text('PRIVACY POLICY'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
