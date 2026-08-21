import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../orders/domain/repositories/order_repository.dart';
import '../../../portfolio/domain/repositories/portfolio_repository.dart';
import '../cubit/feed_settings_cubit.dart';

/// Debug surface for the mock feed. Kept in the app rather than behind a build
/// flag because the stress behaviour is the point of the exercise.
class FeedSettingsPage extends StatelessWidget {
  const FeedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feed settings')),
      body: BlocBuilder<FeedSettingsCubit, FeedSettingsState>(
        builder: (BuildContext context, FeedSettingsState state) {
          final FeedSettingsCubit cubit = context.read<FeedSettingsCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              _Card(
                title: 'Tick rate',
                subtitle:
                    '${state.tickRate} ticks/sec per stock  ·  '
                    '${state.aggregateRate} ticks/sec overall',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Slider(
                      value: state.tickRate.toDouble(),
                      min: AppConstants.minTickRate.toDouble(),
                      max: AppConstants.maxTickRate.toDouble(),
                      divisions:
                          AppConstants.maxTickRate - AppConstants.minTickRate,
                      label: '${state.tickRate}/s',
                      onChanged: (double value) =>
                          cubit.setTickRate(value.round()),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _Preset(
                          label: 'Calm',
                          rate: 1,
                          selected: state.tickRate == 1,
                          onTap: cubit.setTickRate,
                        ),
                        _Preset(
                          label: 'Normal',
                          rate: AppConstants.defaultTickRate,
                          selected:
                              state.tickRate == AppConstants.defaultTickRate,
                          onTap: cubit.setTickRate,
                        ),
                        _Preset(
                          label: 'Stress',
                          rate: 5,
                          selected: state.tickRate == 5,
                          onTap: cubit.setTickRate,
                        ),
                        _Preset(
                          label: 'Extreme',
                          rate: AppConstants.maxTickRate,
                          selected: state.tickRate == AppConstants.maxTickRate,
                          onTap: cubit.setTickRate,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ticks are applied to the book the moment they arrive and '
                      'delivered to the UI at most every '
                      '${AppConstants.uiFlushInterval.inMilliseconds}ms, so a '
                      'faster feed does not mean more widget rebuilds.',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Card(
                title: 'Feed',
                subtitle: state.isRunning ? 'Running' : 'Paused',
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: cubit.toggleRunning,
                    icon: Icon(
                      state.isRunning ? Icons.pause : Icons.play_arrow,
                      size: 18,
                    ),
                    label: Text(state.isRunning ? 'Pause feed' : 'Resume feed'),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _Card(
                title: 'Simulation data',
                subtitle: 'Wallet, holdings and order history on this device',
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmReset(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.down,
                      side: const BorderSide(color: AppColors.down),
                    ),
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('Reset wallet and holdings'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Reset the simulation?'),
        content: const Text(
          'Holdings and order history are cleared and the wallet goes back to '
          'its opening balance. Watchlists are kept.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.down,
              foregroundColor: Colors.white,
              minimumSize: const Size(96, 40),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    await sl<PortfolioRepository>().reset();
    await sl<OrderRepository>().clear();
    messenger.showSnackBar(
      const SnackBar(content: Text('Simulation reset.')),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style:
                AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Preset extends StatelessWidget {
  const _Preset({
    required this.label,
    required this.rate,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int rate;
  final bool selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(rate),
      showCheckmark: false,
      label: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: selected ? AppColors.background : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      backgroundColor: AppColors.surfaceRaised,
      selectedColor: AppColors.accent,
      side: BorderSide(color: selected ? AppColors.accent : AppColors.border),
    );
  }
}
