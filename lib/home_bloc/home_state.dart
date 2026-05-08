import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class HomeState {
  const HomeState({
    required this.isScanStarted,
    required this.isConnected,
    required this.discoveredDevices,
    required this.connectedDeviceDetails,
  });

  final bool isScanStarted;
  final bool isConnected;
  final List<DiscoveredDevice> discoveredDevices;
  final String connectedDeviceDetails;

  factory HomeState.initial() => const HomeState(
        isScanStarted: false,
        isConnected: false,
        discoveredDevices: <DiscoveredDevice>[],
        connectedDeviceDetails: '',
      );

  HomeState copyWith({
    bool? isScanStarted,
    bool? isConnected,
    List<DiscoveredDevice>? discoveredDevices,
    String? connectedDeviceDetails,
  }) {
    return HomeState(
      isScanStarted: isScanStarted ?? this.isScanStarted,
      isConnected: isConnected ?? this.isConnected,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      connectedDeviceDetails: connectedDeviceDetails ?? this.connectedDeviceDetails,
    );
  }
}

