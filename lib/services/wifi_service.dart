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
  // Red de la empresa autorizada
  final String companyNetwork;
  final NetworkInfo _networkInfo = NetworkInfo();

  // Constructor actualizado para validar por red
  WifiService({required this.companyNetwork});

  Future<String?> getCurrentIP() async {
    return await _networkInfo.getWifiIP();
  }

  Future<WifiConnectionResult> checkConnection() async {
    String? wifiIP;
    try {
      wifiIP = await _networkInfo.getWifiIP();
    } on PlatformException {
      return WifiConnectionResult(
        isConnected: false,
        status: 'Error: No se pudo verificar la red.',
        ip: '',
      );
    }

    print('IP detectada: $wifiIP');
    print('Red autorizada: $companyNetwork');

    // Verificar si la IP está en la red de la empresa
    if (wifiIP != null && _isInCompanyNetwork(wifiIP)) {
      return WifiConnectionResult(
        isConnected: true,
        status: 'Conectado a la red de la empresa',
        ip: wifiIP,
      );
    } else {
      return WifiConnectionResult(
        isConnected: false,
        status: 'No estás conectado a la red de la empresa.',
        ip: wifiIP ?? '',
      );
    }
  }

  // Verificar si la IP está en la red de la empresa
  bool _isInCompanyNetwork(String ip) {
    return ip.startsWith(companyNetwork);
  }
}
