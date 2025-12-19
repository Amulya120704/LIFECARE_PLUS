import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;
import '../services/bluetooth_service.dart' as bluetooth_service;

class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({super.key});

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  final bluetooth_service.BluetoothService _bluetoothService = bluetooth_service.BluetoothService();
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeBluetooth();
  }

  Future<void> _initializeBluetooth() async {
    bool initialized = await _bluetoothService.initialize();
    setState(() {
      _isInitialized = initialized;
      if (!initialized) {
        _errorMessage = 'Failed to initialize Bluetooth. Please check permissions.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      appBar: AppBar(
        title: const Text('Bluetooth Devices'),
        backgroundColor: const Color(0xFF1A2332),
        actions: [
          StreamBuilder<bool>(
            stream: _bluetoothService.scanningStream,
            builder: (context, snapshot) {
              bool isScanning = snapshot.data ?? false;
              return IconButton(
                icon: Icon(isScanning ? Icons.stop : Icons.search),
                onPressed: isScanning ? _stopScan : _startScan,
                tooltip: isScanning ? 'Stop Scan' : 'Scan for Devices',
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<bool>(
        stream: _bluetoothService.bluetoothStateStream,
        builder: (context, snapshot) {
          bool isBluetoothOn = snapshot.data ?? false;
          
          if (!_isInitialized) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF00D9FF)),
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage ?? 'Initializing Bluetooth...',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            );
          }

          if (!isBluetoothOn) {
            return _buildBluetoothOffView();
          }

          return RefreshIndicator(
            onRefresh: _refreshDevices,
            color: const Color(0xFF00D9FF),
            child: CustomScrollView(
              slivers: [
                // Connected Devices Section
                SliverToBoxAdapter(
                  child: _buildSectionHeader('Connected Devices', Icons.bluetooth_connected),
                ),
                StreamBuilder<List<fbp.BluetoothDevice>>(
                  stream: _bluetoothService.connectedDevicesStream,
                  builder: (context, snapshot) {
                    List<fbp.BluetoothDevice> devices = snapshot.data ?? [];
                    if (devices.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              'No devices connected',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildConnectedDeviceCard(devices[index]),
                        childCount: devices.length,
                      ),
                    );
                  },
                ),

                // Available Devices Section
                SliverToBoxAdapter(
                  child: _buildSectionHeader('Available Devices', Icons.bluetooth_searching),
                ),
                StreamBuilder<List<fbp.BluetoothDevice>>(
                  stream: _bluetoothService.availableDevicesStream,
                  builder: (context, snapshot) {
                    List<fbp.BluetoothDevice> devices = snapshot.data ?? [];
                    if (devices.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.bluetooth_disabled,
                                  size: 64,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'No devices found',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Tap the search icon to scan for devices',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildAvailableDeviceCard(devices[index]),
                        childCount: devices.length,
                      ),
                    );
                  },
                ),

                // Scanning Indicator
                StreamBuilder<bool>(
                  stream: _bluetoothService.scanningStream,
                  builder: (context, snapshot) {
                    bool isScanning = snapshot.data ?? false;
                    if (!isScanning) {
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    }
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF00D9FF),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Scanning for devices...',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBluetoothOffView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bluetooth_disabled,
              size: 80,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 24),
            const Text(
              'Bluetooth is Turned Off',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please turn on Bluetooth to discover and connect to devices',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _bluetoothService.turnOnBluetooth(),
              icon: const Icon(Icons.bluetooth),
              label: const Text('Turn On Bluetooth'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D9FF),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00D9FF), size: 24),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedDeviceCard(fbp.BluetoothDevice device) {
    return StreamBuilder<fbp.BluetoothConnectionState>(
      stream: device.connectionState,
      initialData: fbp.BluetoothConnectionState.disconnected,
      builder: (context, snapshot) {
        fbp.BluetoothConnectionState state = snapshot.data ?? fbp.BluetoothConnectionState.disconnected;
        bool isConnected = state == fbp.BluetoothConnectionState.connected;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFF1A2332),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isConnected 
                    ? Colors.green.withOpacity(0.2)
                    : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                color: isConnected ? Colors.green : Colors.grey,
              ),
            ),
            title: Text(
              device.platformName.isNotEmpty ? device.platformName : 'Unknown Device',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.remoteId.toString(),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                _buildConnectionStateChip(state),
              ],
            ),
            trailing: PopupMenuButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              color: const Color(0xFF1A2332),
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Device Info', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  onTap: () => Future.delayed(
                    const Duration(milliseconds: 100),
                    () => _showDeviceInfo(device),
                  ),
                ),
                PopupMenuItem(
                  child: const Row(
                    children: [
                      Icon(Icons.usb, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Services', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  onTap: () => Future.delayed(
                    const Duration(milliseconds: 100),
                    () => _showDeviceServices(device),
                  ),
                ),
                PopupMenuItem(
                  child: const Row(
                    children: [
                      Icon(Icons.close, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Disconnect', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  onTap: () => Future.delayed(
                    const Duration(milliseconds: 100),
                    () => _disconnectDevice(device),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvailableDeviceCard(fbp.BluetoothDevice device) {
    return StreamBuilder<fbp.BluetoothConnectionState>(
      stream: device.connectionState,
      initialData: fbp.BluetoothConnectionState.disconnected,
      builder: (context, snapshot) {
        fbp.BluetoothConnectionState state = snapshot.data ?? fbp.BluetoothConnectionState.disconnected;
        bool isConnected = state == fbp.BluetoothConnectionState.connected;
        bool isConnecting = state == fbp.BluetoothConnectionState.connecting;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFF1A2332),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00D9FF).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.bluetooth,
                color: Color(0xFF00D9FF),
              ),
            ),
            title: Text(
              device.platformName.isNotEmpty ? device.platformName : 'Unknown Device',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.remoteId.toString(),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                _buildConnectionStateChip(state),
              ],
            ),
            trailing: isConnecting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF00D9FF),
                    ),
                  )
                : ElevatedButton(
                    onPressed: isConnected ? null : () => _connectToDevice(device),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isConnected 
                          ? Colors.green 
                          : const Color(0xFF00D9FF),
                      foregroundColor: Colors.black,
                    ),
                    child: Text(isConnected ? 'Connected' : 'Connect'),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildConnectionStateChip(fbp.BluetoothConnectionState state) {
    Color color;
    String text;
    IconData icon;

    switch (state) {
      case fbp.BluetoothConnectionState.connected:
        color = Colors.green;
        text = 'Connected';
        icon = Icons.check_circle;
        break;
      case fbp.BluetoothConnectionState.connecting:
        color = Colors.orange;
        text = 'Connecting...';
        icon = Icons.sync;
        break;
      case fbp.BluetoothConnectionState.disconnecting:
        color = Colors.orange;
        text = 'Disconnecting...';
        icon = Icons.sync;
        break;
      default:
        color = Colors.grey;
        text = 'Disconnected';
        icon = Icons.cancel;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startScan() async {
    await _bluetoothService.startScan(timeout: const Duration(seconds: 15));
  }

  Future<void> _stopScan() async {
    await _bluetoothService.stopScan();
  }

  Future<void> _refreshDevices() async {
    if (_bluetoothService.isBluetoothOn) {
      await _bluetoothService.startScan(timeout: const Duration(seconds: 5));
    }
  }

  Future<void> _connectToDevice(fbp.BluetoothDevice device) async {
    bool connected = await _bluetoothService.connectToDevice(device);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            connected 
                ? 'Connected to ${device.platformName}'
                : 'Failed to connect to ${device.platformName}',
          ),
          backgroundColor: connected ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _disconnectDevice(fbp.BluetoothDevice device) async {
    await _bluetoothService.disconnectDevice(device);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Disconnected from ${device.platformName}'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _showDeviceInfo(fbp.BluetoothDevice device) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: Text(
          device.platformName.isNotEmpty ? device.platformName : 'Device Info',
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Name', device.platformName.isNotEmpty ? device.platformName : 'Unknown'),
              const SizedBox(height: 8),
              _buildInfoRow('ID', device.remoteId.toString()),
              const SizedBox(height: 8),
              StreamBuilder<fbp.BluetoothConnectionState>(
                stream: device.connectionState,
                initialData: fbp.BluetoothConnectionState.disconnected,
                builder: (context, snapshot) {
                  return _buildInfoRow(
                    'Status',
                    snapshot.data?.toString().split('.').last ?? 'Unknown',
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Future<void> _showDeviceServices(fbp.BluetoothDevice device) async {
    if (!device.isConnected) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Device must be connected to view services'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: const Text(
          'Device Services',
          style: TextStyle(color: Colors.white),
        ),
        content: FutureBuilder<List<fbp.BluetoothService>>(
          future: _bluetoothService.discoverServices(device),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00D9FF)),
              );
            }

            if (snapshot.hasError) {
              return Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              );
            }

            List<fbp.BluetoothService> services = snapshot.data ?? [];
            if (services.isEmpty) {
              return const Text(
                'No services found',
                style: TextStyle(color: Colors.grey),
              );
            }

            return SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: services.length,
                itemBuilder: (context, index) {
                  fbp.BluetoothService service = services[index];
                  return ExpansionTile(
                    title: Text(
                      service.uuid.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    children: service.characteristics.map((characteristic) {
                      return ListTile(
                        title: Text(
                          characteristic.uuid.toString(),
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        subtitle: Text(
                          'Properties: ${characteristic.properties.toString()}',
                          style: const TextStyle(color: Colors.grey, fontSize: 10),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}

