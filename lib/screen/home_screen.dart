import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:simple_logger/simple_logger.dart';

import '../home_bloc/home_cubit.dart';
import '../home_bloc/home_state.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SimpleLogger logger = SimpleLogger();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(logger: logger),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("KT Session"),
            ),
            body: Column(
              children: [
                Center(
                  child: TextButton(
                    onPressed: () {
                      state.isScanStarted ? context.read<HomeCubit>().stopScan() : context.read<HomeCubit>().startScan();
                    },
                    child: Text(state.isScanStarted ? "Stop Scan" : "Start Scan"),
                  ),
                ),
                SizedBox(
                  height: 400,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: state.discoveredDevices.length,
                    itemBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: const EdgeInsets.all(5),
                        child: Container(
                          height: 60,
                          color: Colors.greenAccent,
                          child: Center(
                            child: TextButton(
                              child: Text(state.discoveredDevices[index].name),
                              onPressed: () {
                                final DiscoveredDevice selectedDevice = state.discoveredDevices[index];
                                context.read<HomeCubit>().connectToDevice(selectedDevice);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(state.connectedDeviceDetails),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void initState() {
    checkPermissions();
    super.initState();
  }

  void checkPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
      Permission.bluetoothAdvertise,
    ].request();

    logger.info("PermissionStatus -- $statuses");
  }
}