import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:simple_logger/simple_logger.dart';

import '../blutooth/communication_handler.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    CommunicationHandler? communicationHandler,
    SimpleLogger? logger,
  })  : _communicationHandler = communicationHandler ?? CommunicationHandler(),
        _logger = logger ?? SimpleLogger(),
        super(HomeState.initial());

  final CommunicationHandler _communicationHandler;
  final SimpleLogger _logger;

  void startScan() {
    // Mirror existing behavior: start scan, mark as started, and clear list.
    emit(state.copyWith(isScanStarted: true, discoveredDevices: const <DiscoveredDevice>[]));

    _communicationHandler.startScan((scanDevice) {
      _logger.info("Scan device: ${scanDevice.name}");

      final alreadyInList = state.discoveredDevices.firstWhereOrNull((d) => d.id == scanDevice.id) != null;
      if (alreadyInList) return;

      _logger.info("Added new device to list: ${scanDevice.name}");
      final updated = List<DiscoveredDevice>.of(state.discoveredDevices)..add(scanDevice);
      emit(state.copyWith(discoveredDevices: updated));
    });
  }

  Future<void> stopScan() async {
    await _communicationHandler.stopScan();
    emit(state.copyWith(isScanStarted: false));
  }

  Future<void> connectToDevice(DiscoveredDevice selectedDevice) async {
    await stopScan();

    _communicationHandler.connectToDevice(selectedDevice, (isConnected) {
      if (isConnected) {
        emit(
          state.copyWith(
            isConnected: true,
            connectedDeviceDetails: "Connected Device Details\n\n$selectedDevice",
          ),
        );
      } else {
        emit(
          state.copyWith(
            isConnected: false,
            connectedDeviceDetails: "",
          ),
        );
      }
    });
  }

  @override
  Future<void> close() async {
    // Best-effort cleanup.
    try {
      await _communicationHandler.stopScan();
    } catch (_) {}
    return super.close();
  }
}

