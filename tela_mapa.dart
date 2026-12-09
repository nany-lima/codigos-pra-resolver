import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Dados prontos para exibir no mapa.
class DadosMapa {
  final LatLng minhaLocalizacao;
  final LatLng destino;
  final double distanciaKm;
  final Set<Marker> markers;

  DadosMapa({
    required this.minhaLocalizacao,
    required this.destino,
    required this.distanciaKm,
    required this.markers,
  });
}

/// Tela: "Estude presencialmente" - mostra a distância até o IFAL Arapiraca.
class TelaMapa extends StatefulWidget {
  const TelaMapa({super.key});

  @override
  State<TelaMapa> createState() => _TelaMapaState();
}

class _TelaMapaState extends State<TelaMapa> {
  // Ponto fixo de destino (IFAL - Arapiraca)
  static const LatLng _locationIFAL =
  LatLng(-9.745411162105748, -36.631326404465156);

  late Future<DadosMapa> _futureDados;

  @override
  void initState() {
    super.initState();
    _futureDados = _carregarDados();
  }

  void _tentarNovamente() {
    setState(() {
      _futureDados = _carregarDados();
    });
  }

  /// Verifica serviço + permissões e devolve a posição atual.
  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('O serviço de localização está desligado.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permissão de localização negada.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Permissão negada permanentemente. Ative nas Configurações do aparelho.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<DadosMapa> _carregarDados() async {
    final position = await _determinePosition();
    final myLocation = LatLng(position.latitude, position.longitude);

    // Distância em metros (linha reta) -> converte para km
    final distanciaMetros = Geolocator.distanceBetween(
      myLocation.latitude,
      myLocation.longitude,
      _locationIFAL.latitude,
      _locationIFAL.longitude,
    );
    final distanciaKm = distanciaMetros / 1000;

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('1'),
        position: myLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Você está aqui!'),
      ),
      Marker(
        markerId: const MarkerId('2'),
        position: _locationIFAL,
        infoWindow: InfoWindow(
          title: 'IFAL - Arapiraca',
          snippet: 'Distância de ${distanciaKm.toStringAsFixed(2)} km',
        ),
      ),
    };

    return DadosMapa(
      minhaLocalizacao: myLocation,
      destino: _locationIFAL,
      distanciaKm: distanciaKm,
      markers: markers,
    );
  }

  /// Enquadra os dois pontos na tela.
  void _enquadrar(GoogleMapController controller, DadosMapa dados) async {
    final a = dados.minhaLocalizacao;
    final b = dados.destino;
    if (a.latitude == b.latitude && a.longitude == b.longitude) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        a.latitude < b.latitude ? a.latitude : b.latitude,
        a.longitude < b.longitude ? a.longitude : b.longitude,
      ),
      northeast: LatLng(
        a.latitude > b.latitude ? a.latitude : b.latitude,
        a.longitude > b.longitude ? a.longitude : b.longitude,
      ),
    );

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
    } catch (_) {
      // se o mapa ainda não tiver tamanho, mantém a câmera inicial
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFE9DE1),
        title: Text('Estude presencialmente', style: GoogleFonts.chewy()),
        centerTitle: true,
      ),
      body: FutureBuilder<DadosMapa>(
        future: _futureDados,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Obtendo sua localização...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_off, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _tentarNovamente,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                    TextButton(
                      onPressed: () => Geolocator.openAppSettings(),
                      child: const Text('Abrir configurações do app'),
                    ),
                  ],
                ),
              ),
            );
          }

          final dados = snapshot.data!;
          return Column(
            children: [
              Container(
                width: double.infinity,
                color: const Color(0xFFFDB4E8),
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Você está a ${dados.distanciaKm.toStringAsFixed(2)} km do IFAL - Arapiraca (em linha reta).',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: GoogleMap(
                  mapType: MapType.normal,
                  markers: dados.markers,
                  initialCameraPosition:
                  CameraPosition(target: dados.minhaLocalizacao, zoom: 14),
                  onMapCreated: (controller) => _enquadrar(controller, dados),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}