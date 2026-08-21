import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/repositories/market_repository.dart';

class FeedSettingsState extends Equatable {
  const FeedSettingsState({required this.tickRate, required this.isRunning});

  final int tickRate;
  final bool isRunning;

  /// Total prints per second across the 10 instruments.
  int get aggregateRate => tickRate * 10;

  @override
  List<Object?> get props => <Object?>[tickRate, isRunning];
}

/// Debug controls for the mock feed: tick rate and pause/resume.
class FeedSettingsCubit extends Cubit<FeedSettingsState> {
  FeedSettingsCubit(this._repository)
      : super(
          FeedSettingsState(
            tickRate: _repository.tickRate,
            isRunning: _repository.isRunning,
          ),
        );

  final MarketRepository _repository;

  Future<void> setTickRate(int rate) async {
    await _repository.setTickRate(rate);
    emit(
      FeedSettingsState(
        tickRate: _repository.tickRate,
        isRunning: _repository.isRunning,
      ),
    );
  }

  void toggleRunning() {
    if (_repository.isRunning) {
      _repository.pause();
    } else {
      _repository.resume();
    }
    emit(
      FeedSettingsState(
        tickRate: _repository.tickRate,
        isRunning: _repository.isRunning,
      ),
    );
  }
}
