import 'package:network_info_plus/network_info_plus.dart';
import 'package:flutter/services.dart';

class WifiConnectionResult {
  final bool isConnected;
  final String status;
  final String ip;

  WifiConnectionResult({
    required this.isConnected,
    required this.status,
    required this.ip,
  });
}

class WifiService {
  // Cambia esto para que sea la MAC del router de la empresa
  final String companyBssid;
  final NetworkInfo _networkInfo = NetworkInfo();

  // Actualiza el constructor
  WifiService({required this.companyBssid});

  Future<String?> getCurrentBssid() async {
    return await _networkInfo.getWifiBSSID();
  }

  Future<WifiConnectionResult> checkConnection() async {
    String? wifiBSSID;
    String? wifiIP;
    try {
      wifiBSSID = await _networkInfo.getWifiBSSID(); // <-- OBTENER BSSID
      wifiIP = await _networkInfo.getWifiIP();
    } on PlatformException {
      return WifiConnectionResult(
        isConnected: false,
        status: 'Error: No se pudo verificar la red.',
        ip: '',
      );
    }

    print('BSSID detectado: $wifiBSSID');
    print('BSSID de la empresa: $companyBssid');

    if (wifiBSSID == companyBssid) {
      // <-- COMPARAR BSSID
      return WifiConnectionResult(
        isConnected: true,
        status: 'Conectado a la red de la empresa',
        ip: wifiIP ?? 'No disponible',
      );
    } else {
      return WifiConnectionResult(
        isConnected: false,
        status: 'No estás en la red de la empresa.', // Mensaje más genérico
        ip: '',
      );
    }
  }
}
