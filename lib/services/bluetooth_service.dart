import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;
import 'package:permission_handler/permission_handler.dart';

class BluetoothService {
  static final BluetoothService _instance = BluetoothService._internal();
  factory BluetoothService() => _instance;
  BluetoothService._internal();

  // Device management
  StreamSubscription<List<fbp.ScanResult>>? _scanSubscription;
  StreamSubscription<fbp.BluetoothAdapterState>? _adapterStateSubscription;
  final Map<String, StreamSubscription<fbp.BluetoothConnectionState>> _connectionSubscriptions = {};
  final List<fbp.BluetoothDevice> _connectedDevices = [];
  final Map<String, fbp.BluetoothDevice> _availableDevicesMap = {};
  List<fbp.BluetoothDevice> _availableDevices = [];
  bool _isScanning = false;
  bool _isBluetoothOn = false;
  bool _isInitialized = false;

  // Getters
  List<fbp.BluetoothDevice> get connectedDevices => List.unmodifiable(_connectedDevices);
  List<fbp.BluetoothDevice> get availableDevices => List.unmodifiable(_availableDevices);
  bool get isScanning => _isScanning;
  bool get isBluetoothOn => _isBluetoothOn;
  bool get isInitialized => _isInitialized;

  // Stream controllers for UI updates
  final StreamController<List<fbp.BluetoothDevice>> _connectedDevicesController = 
      StreamController<List<fbp.BluetoothDevice>>.broadcast();
  final StreamController<List<fbp.BluetoothDevice>> _availableDevicesController = 
      StreamController<List<fbp.BluetoothDevice>>.broadcast();
  final StreamController<bool> _scanningController = 
      StreamController<bool>.broadcast();
  final StreamController<bool> _bluetoothStateController = 
      StreamController<bool>.broadcast();
  final StreamController<Map<String, fbp.BluetoothConnectionState>> _connectionStatesController =
      StreamController<Map<String, fbp.BluetoothConnectionState>>.broadcast();

  // Streams
  Stream<List<fbp.BluetoothDevice>> get connectedDevicesStream => 
      _connectedDevicesController.stream;
  Stream<List<fbp.BluetoothDevice>> get availableDevicesStream => 
      _availableDevicesController.stream;
  Stream<bool> get scanningStream => _scanningController.stream;
  Stream<bool> get bluetoothStateStream => _bluetoothStateController.stream;
  Stream<Map<String, fbp.BluetoothConnectionState>> get connectionStatesStream =>
      _connectionStatesController.stream;

  Future<bool> initialize() async {
    if (_isInitialized) {
      print('Bluetooth already initialized');
      return true;
    }

    try {
      // Check if Bluetooth is supported first
      bool isSupported = await fbp.FlutterBluePlus.isSupported;
      if (!isSupported) {
        print('Bluetooth is not supported on this device');
        _isInitialized = false;
        return false;
      }

      // Try to get initial Bluetooth state without requiring permissions first
      try {
        fbp.BluetoothAdapterState initialState = await fbp.FlutterBluePlus.adapterState.first;
        _isBluetoothOn = initialState == fbp.BluetoothAdapterState.on;
        _bluetoothStateController.add(_isBluetoothOn);
        print('Initial Bluetooth state: ${initialState.name}');
      } catch (e) {
        print('Could not get initial Bluetooth state: $e');
        _isBluetoothOn = false;
        _bluetoothStateController.add(_isBluetoothOn);
      }

      // Listen to Bluetooth state changes
      _adapterStateSubscription = fbp.FlutterBluePlus.adapterState.listen((state) {
        bool wasOn = _isBluetoothOn;
        _isBluetoothOn = state == fbp.BluetoothAdapterState.on;
        _bluetoothStateController.add(_isBluetoothOn);
        print('Bluetooth state changed: $state');
        
        // If Bluetooth was turned off, disconnect all devices
        if (wasOn && !_isBluetoothOn) {
          _handleBluetoothTurnedOff();
        }
        
        // If Bluetooth was turned on, refresh connected devices
        if (!wasOn && _isBluetoothOn) {
          _refreshConnectedDevices();
        }
      });

      // Request permissions but don't fail if they're not all granted
      bool hasPermission = await _requestPermissions();
      if (hasPermission) {
        print('All Bluetooth permissions granted');
      } else {
        print('Some Bluetooth permissions not granted, but continuing anyway');
      }

      // Load previously connected devices
      await _loadConnectedDevices();

      _isInitialized = true;
      print('Bluetooth initialized successfully');
      return true;
    } catch (e) {
      print('Error initializing Bluetooth: $e');
      // Even if there's an error, try to set up basic functionality
      _isBluetoothOn = false;
      _bluetoothStateController.add(_isBluetoothOn);
      _isInitialized = false;
      return false;
    }
  }

  Future<void> _loadConnectedDevices() async {
    try {
      List<fbp.BluetoothDevice> systemDevices = await fbp.FlutterBluePlus.systemDevices([]);
      for (var device in systemDevices) {
        if (device.isConnected) {
          _connectedDevices.add(device);
          _monitorDeviceConnection(device);
        }
      }
      _connectedDevicesController.add(_connectedDevices);
      print('Loaded ${_connectedDevices.length} connected devices');
    } catch (e) {
      print('Error loading connected devices: $e');
    }
  }

  void _handleBluetoothTurnedOff() {
    print('Bluetooth turned off, clearing devices');
    _connectedDevices.clear();
    _availableDevices.clear();
    _availableDevicesMap.clear();
    _connectedDevicesController.add(_connectedDevices);
    _availableDevicesController.add(_availableDevices);
    
    // Cancel all connection subscriptions
    for (var subscription in _connectionSubscriptions.values) {
      subscription.cancel();
    }
    _connectionSubscriptions.clear();
  }

  Future<void> _refreshConnectedDevices() async {
    try {
      List<fbp.BluetoothDevice> systemDevices = await fbp.FlutterBluePlus.systemDevices([]);
      _connectedDevices.clear();
      for (var device in systemDevices) {
        if (device.isConnected) {
          _connectedDevices.add(device);
          _monitorDeviceConnection(device);
        }
      }
      _connectedDevicesController.add(_connectedDevices);
    } catch (e) {
      print('Error refreshing connected devices: $e');
    }
  }

  void _monitorDeviceConnection(fbp.BluetoothDevice device) {
    String deviceId = device.remoteId.toString();
    
    // Cancel existing subscription if any
    _connectionSubscriptions[deviceId]?.cancel();
    
    // Monitor connection state
    _connectionSubscriptions[deviceId] = device.connectionState.listen((state) {
      print('Device ${device.platformName} connection state: $state');
      
      if (state == fbp.BluetoothConnectionState.disconnected) {
        _connectedDevices.removeWhere((d) => d.remoteId == device.remoteId);
        _connectionSubscriptions[deviceId]?.cancel();
        _connectionSubscriptions.remove(deviceId);
        _connectedDevicesController.add(_connectedDevices);
      } else if (state == fbp.BluetoothConnectionState.connected) {
        if (!_connectedDevices.any((d) => d.remoteId == device.remoteId)) {
          _connectedDevices.add(device);
          _connectedDevicesController.add(_connectedDevices);
        }
      }
    });
  }

  Future<bool> _requestPermissions() async {
    try {
      // Request Bluetooth permissions
      Map<Permission, PermissionStatus> statuses = await [
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.location,
        Permission.locationWhenInUse,
      ].request();

      print('Permission statuses: $statuses');
      
      // For Android 12+, the basic bluetooth permission is not needed
      // Only check the essential permissions for newer Android versions
      bool bluetoothConnectGranted = statuses[Permission.bluetoothConnect]?.isGranted ?? false;
      bool bluetoothScanGranted = statuses[Permission.bluetoothScan]?.isGranted ?? false;
      bool locationGranted = statuses[Permission.location]?.isGranted ?? false;
      
      // Only require bluetoothConnect, bluetoothScan, and location
      bool essentialPermissionsGranted = bluetoothConnectGranted && bluetoothScanGranted && locationGranted;
      
      print('Essential Bluetooth permissions granted: $essentialPermissionsGranted');
      print('  - Bluetooth Connect: $bluetoothConnectGranted');
      print('  - Bluetooth Scan: $bluetoothScanGranted');
      print('  - Location: $locationGranted');
      
      return essentialPermissionsGranted;
    } catch (e) {
      print('Error requesting permissions: $e');
      return false;
    }
  }

  Future<void> turnOnBluetooth() async {
    try {
      await fbp.FlutterBluePlus.turnOn();
      print('Bluetooth turn on requested');
    } catch (e) {
      print('Error turning on Bluetooth: $e');
    }
  }

  Future<bool> hasMinimumPermissions() async {
    try {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.location,
      ].request();

      bool bluetoothConnectGranted = statuses[Permission.bluetoothConnect]?.isGranted ?? false;
      bool bluetoothScanGranted = statuses[Permission.bluetoothScan]?.isGranted ?? false;
      bool locationGranted = statuses[Permission.location]?.isGranted ?? false;
      
      return bluetoothConnectGranted && bluetoothScanGranted && locationGranted;
    } catch (e) {
      print('Error checking minimum permissions: $e');
      return false;
    }
  }

  Future<void> startScan({Duration timeout = const Duration(seconds: 10)}) async {
    if (_isScanning) {
      print('Scan already in progress');
      return;
    }
    
    if (!_isBluetoothOn) {
      print('Bluetooth is off, attempting to turn on...');
      await turnOnBluetooth();
      // Wait a bit for Bluetooth to turn on
      await Future.delayed(const Duration(seconds: 2));
      if (!_isBluetoothOn) {
        print('Bluetooth still off, cannot scan');
        return;
      }
    }

    try {
      // Check permissions before scanning
      bool hasPermission = await hasMinimumPermissions();
      if (!hasPermission) {
        print('Cannot scan without proper permissions');
        return;
      }

      _isScanning = true;
      _scanningController.add(true);
      _availableDevices.clear();
      _availableDevicesMap.clear();
      _availableDevicesController.add(_availableDevices);

      _scanSubscription = fbp.FlutterBluePlus.scanResults.listen((results) {
        for (var result in results) {
          fbp.BluetoothDevice device = result.device;
          String deviceId = device.remoteId.toString();
          
          // Only add devices with names or known device types
          if (device.platformName.isNotEmpty || _isKnownDeviceType(device)) {
            if (!_availableDevicesMap.containsKey(deviceId)) {
              _availableDevicesMap[deviceId] = device;
            }
          }
        }
        
        _availableDevices = _availableDevicesMap.values.toList();
        _availableDevicesController.add(_availableDevices);
      });

      await fbp.FlutterBluePlus.startScan(
        timeout: timeout,
        withServices: [],
      );
      print('Bluetooth scan started successfully');
      
      // Auto-stop after timeout
      Future.delayed(timeout, () {
        if (_isScanning) {
          stopScan();
        }
      });
    } catch (e) {
      print('Error starting scan: $e');
      _isScanning = false;
      _scanningController.add(false);
    }
  }

  bool _isKnownDeviceType(fbp.BluetoothDevice device) {
    // Check if device has any services that indicate it's a health device
    // This is a simple heuristic - you can expand this
    return device.platformName.isNotEmpty || 
           device.remoteId.toString().isNotEmpty;
  }

  Future<void> stopScan() async {
    if (!_isScanning) return;

    try {
      await fbp.FlutterBluePlus.stopScan();
      await _scanSubscription?.cancel();
      _scanSubscription = null;
      _isScanning = false;
      _scanningController.add(false);
    } catch (e) {
      print('Error stopping scan: $e');
    }
  }

  Future<bool> connectToDevice(fbp.BluetoothDevice device, {Duration timeout = const Duration(seconds: 15)}) async {
    try {
      if (!_isBluetoothOn) {
        print('Bluetooth is off, cannot connect');
        return false;
      }

      // Check if already connected
      if (device.isConnected) {
        print('Device already connected');
        if (!_connectedDevices.any((d) => d.remoteId == device.remoteId)) {
          _connectedDevices.add(device);
          _monitorDeviceConnection(device);
          _connectedDevicesController.add(_connectedDevices);
        }
        return true;
      }

      print('Connecting to device: ${device.platformName}');
      
      // Set connection timeout
      await device.connect(
        timeout: timeout,
        autoConnect: false,
      );

      // Wait for connection to establish
      await device.connectionState
          .where((state) => state == fbp.BluetoothConnectionState.connected)
          .timeout(timeout)
          .first;

      if (!_connectedDevices.any((d) => d.remoteId == device.remoteId)) {
        _connectedDevices.add(device);
        _monitorDeviceConnection(device);
        _connectedDevicesController.add(_connectedDevices);
      }

      print('Successfully connected to ${device.platformName}');
      return true;
    } catch (e) {
      print('Error connecting to device: $e');
      return false;
    }
  }

  Future<void> disconnectDevice(fbp.BluetoothDevice device) async {
    try {
      String deviceId = device.remoteId.toString();
      print('Disconnecting device: ${device.platformName}');
      
      await device.disconnect();
      
      _connectedDevices.removeWhere((d) => d.remoteId == device.remoteId);
      _connectionSubscriptions[deviceId]?.cancel();
      _connectionSubscriptions.remove(deviceId);
      _connectedDevicesController.add(_connectedDevices);
      
      print('Successfully disconnected from ${device.platformName}');
    } catch (e) {
      print('Error disconnecting device: $e');
      // Still remove from list even if disconnect fails
      _connectedDevices.removeWhere((d) => d.remoteId == device.remoteId);
      _connectedDevicesController.add(_connectedDevices);
    }
  }

  Future<void> disconnectAllDevices() async {
    for (fbp.BluetoothDevice device in _connectedDevices) {
      await disconnectDevice(device);
    }
  }

  Future<List<fbp.BluetoothService>> discoverServices(fbp.BluetoothDevice device) async {
    try {
      if (!device.isConnected) {
        print('Device not connected, cannot discover services');
        return [];
      }
      
      List<fbp.BluetoothService> services = await device.discoverServices();
      print('Discovered ${services.length} services for ${device.platformName}');
      return services;
    } catch (e) {
      print('Error discovering services: $e');
      return [];
    }
  }

  Future<List<fbp.BluetoothCharacteristic>> getCharacteristics(
    fbp.BluetoothDevice device,
    String serviceUuid,
  ) async {
    try {
      List<fbp.BluetoothService> services = await discoverServices(device);
      for (var service in services) {
        if (service.uuid.toString().toLowerCase() == serviceUuid.toLowerCase()) {
          return service.characteristics;
        }
      }
      return [];
    } catch (e) {
      print('Error getting characteristics: $e');
      return [];
    }
  }

  Future<bool> readCharacteristic(
    fbp.BluetoothCharacteristic characteristic,
  ) async {
    try {
      await characteristic.read();
      return true;
    } catch (e) {
      print('Error reading characteristic: $e');
      return false;
    }
  }

  Future<bool> writeCharacteristic(
    fbp.BluetoothCharacteristic characteristic,
    List<int> value, {
    bool withoutResponse = false,
  }) async {
    try {
      if (withoutResponse) {
        await characteristic.write(value, withoutResponse: true);
      } else {
        await characteristic.write(value);
      }
      return true;
    } catch (e) {
      print('Error writing characteristic: $e');
      return false;
    }
  }

  Future<Stream<List<int>>?> subscribeToCharacteristic(
    fbp.BluetoothCharacteristic characteristic,
  ) async {
    try {
      await characteristic.setNotifyValue(true);
      return characteristic.lastValueStream;
    } catch (e) {
      print('Error subscribing to characteristic: $e');
      return null;
    }
  }

  Future<bool> unsubscribeFromCharacteristic(
    fbp.BluetoothCharacteristic characteristic,
  ) async {
    try {
      await characteristic.setNotifyValue(false);
      return true;
    } catch (e) {
      print('Error unsubscribing from characteristic: $e');
      return false;
    }
  }

  Future<fbp.BluetoothConnectionState> getDeviceConnectionState(
    fbp.BluetoothDevice device,
  ) async {
    try {
      return device.connectionState.first;
    } catch (e) {
      print('Error getting device connection state: $e');
      return fbp.BluetoothConnectionState.disconnected;
    }
  }

  bool isDeviceConnected(fbp.BluetoothDevice device) {
    return _connectedDevices.any((d) => d.remoteId == device.remoteId) &&
           device.isConnected;
  }

  void clearAvailableDevices() {
    _availableDevices.clear();
    _availableDevicesMap.clear();
    _availableDevicesController.add(_availableDevices);
  }

  void dispose() {
    _scanSubscription?.cancel();
    _adapterStateSubscription?.cancel();
    
    for (var subscription in _connectionSubscriptions.values) {
      subscription.cancel();
    }
    _connectionSubscriptions.clear();
    
    _connectedDevicesController.close();
    _availableDevicesController.close();
    _scanningController.close();
    _bluetoothStateController.close();
    _connectionStatesController.close();
    
    _isInitialized = false;
  }
}
