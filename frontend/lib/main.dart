import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/api_service.dart';

import 'dart:async';

import 'package:flutter/services.dart';

const bg = Color(0xFF031B17);
const panel = Color(0xFF092C28);
const panel2 = Color(0xFF103A35);
const neon = Color(0xFF56F34D);
const muted = Color(0xFFA6BCB7);

void main() => runApp(const RotaVerdeApp());

class RotaVerdeApp extends StatelessWidget {
  const RotaVerdeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Rota Verde',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: neon,
        brightness: Brightness.dark,
      ),
      fontFamily: 'Roboto',
    ),
    home: const RotaVerdeHome(),
  );
}

class RotaVerdeHome extends StatefulWidget {
  const RotaVerdeHome({super.key});
  @override
  State<RotaVerdeHome> createState() => _RotaVerdeHomeState();
}

class _RotaVerdeHomeState extends State<RotaVerdeHome> {
  int page = 0;
  int tab = 0;
  bool verificandoSessao = true;

  Future<void> tratarBotaoVoltar() async {
    switch (page) {
      case 0:
        return;

      case 1:
        final sair = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: panel,
            title: const Text('Sair do Rota Verde?'),
            content: const Text(
              'Tem certeza de que deseja fechar o aplicativo?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Sair', style: TextStyle(color: neon)),
              ),
            ],
          ),
        );

        if (sair == true && mounted) {
          SystemNavigator.pop();
        }
        return;

      case 2:
        setState(() {
          page = 1;
          tab = 0;
        });
        return;

      case 3:
        setState(() => page = 2);
        carregarRelatosMapa();
        return;

      case 4:
        setState(() {
          page = 1;
          tab = 0;
        });
        return;

      case 5:
        setState(() => page = 4);
        return;

      case 6:
      case 7:
      case 8:
        setState(() {
          page = 1;
          tab = 0;
        });
        return;
    }
  }

  bool bike = false;
  bool sound = true;
  final MapController mapController = MapController();
  LatLng? userLocation;
  LatLng? localizacaoOcorrenciaSelecionada;
  bool locating = false;
  bool mapReady = false;

  // Estados do cálculo de rotas
  LatLng? destinationLocation;
  List<LatLng> rotaPontos = [];
  Map<String, dynamic>? dadosRota;
  bool calculandoRota = false;
  String? erroRota;

  Future<void> locateUser() async {
    if (locating) return;
    setState(() => locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted)
          showMessage(
            'Ative a localização (GPS) nas configurações do dispositivo.',
          );
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        if (mounted) showMessage('Permissão de localização não concedida.');
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted)
          showMessage(
            'Permissão bloqueada. Libere a localização nas configurações do aplicativo.',
          );
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      final point = LatLng(position.latitude, position.longitude);
      setState(() => userLocation = point);
      if (mapReady) mapController.move(point, 16);
      showMessage('Localização encontrada!');
    } catch (error) {
      if (mounted) showMessage('Não foi possível obter a localização: $error');
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  String destination = 'Shopping Bosque Grão-Pará';
  final destinationController = TextEditingController();
  // Estados do autocomplete de destinos
  List<Map<String, dynamic>> sugestoesDestino = [];
  Timer? debounceDestino;
  bool buscandoSugestoes = false;
  int requisicaoSugestoes = 0;
  final reportController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String userName = 'Visitante';
  String userEmail = '';
  String get chaveHistoricoRotas =>
      'rotas_recentes_${userEmail.isEmpty ? 'visitante' : userEmail.toLowerCase()}';
  String reportType = 'Buraco na via';
  final List<String> reports = [];
  List<Map<String, dynamic>> relatosBackend = [];
  final Set<int> relatosExcluindo = {};
  bool carregandoRelatos = false;
  String? erroRelatos;
  // Relatos comunitários exibidos no mapa
  List<Map<String, dynamic>> relatosMapaBackend = [];
  bool carregandoRelatosMapa = false;
  String? erroRelatosMapa;
  final List<String> recent = [];

  Future<void> buscarSugestoes(String consulta) async {
    debounceDestino?.cancel();

    final texto = consulta.trim();
    final numeroRequisicao = ++requisicaoSugestoes;

    if (texto.length < 3) {
      setState(() {
        sugestoesDestino = [];
        buscandoSugestoes = false;
      });
      return;
    }

    debounceDestino = Timer(const Duration(milliseconds: 400), () async {
      if (!mounted) return;

      setState(() {
        buscandoSugestoes = true;
      });

      try {
        final resultados = await ApiService.buscarSugestoesDestino(texto);

        if (!mounted || numeroRequisicao != requisicaoSugestoes) return;

        setState(() {
          sugestoesDestino = resultados;
          buscandoSugestoes = false;
        });
      } catch (e) {
        if (!mounted || numeroRequisicao != requisicaoSugestoes) return;

        setState(() {
          sugestoesDestino = [];
          buscandoSugestoes = false;
        });

        debugPrint('Erro ao buscar sugestões: $e');
      }
    });
  }

  Future<void> carregarHistoricoRotas() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final rotasSalvas = prefs.getStringList(chaveHistoricoRotas) ?? [];

      if (!mounted) return;

      setState(() {
        recent
          ..clear()
          ..addAll(rotasSalvas);
      });
    } catch (e) {
      debugPrint('Erro ao carregar histórico de rotas: $e');
    }
  }

  Future<void> salvarHistoricoRota(String destino) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final rotasSalvas = prefs.getStringList(chaveHistoricoRotas) ?? [];

      rotasSalvas.remove(destino);
      rotasSalvas.insert(0, destino);

      if (rotasSalvas.length > 10) {
        rotasSalvas.removeRange(10, rotasSalvas.length);
      }

      await prefs.setStringList(chaveHistoricoRotas, rotasSalvas);

      if (!mounted) return;

      setState(() {
        recent
          ..clear()
          ..addAll(rotasSalvas);
      });
    } catch (e) {
      debugPrint('Erro ao salvar histórico de rotas: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    restaurarSessao();
    carregarHistoricoRotas();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        locateUser();
      }
    });
  }

  Future<void> restaurarSessao() async {
    try {
      final dados = await ApiService.buscarPerfil();

      if (!mounted) return;

      setState(() {
        userName = dados['nome'] ?? 'Usuário';
        userEmail = dados['email'] ?? '';
        page = 1;
        tab = 0;
      });

      await carregarHistoricoRotas();
    } catch (e) {
      debugPrint('Não foi possível restaurar a sessão: $e');
    } finally {
      if (mounted) {
        setState(() {
          verificandoSessao = false;
        });
      }
    }
  }

  Future<void> carregarRelatos() async {
    setState(() {
      carregandoRelatos = true;
      erroRelatos = null;
    });

    try {
      final dados = await ApiService.listarRelatos();

      if (!mounted) return;

      setState(() {
        relatosBackend = dados;
        carregandoRelatos = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregandoRelatos = false;
        erroRelatos = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> excluirRelato(Map<String, dynamic> relato) async {
    final id = int.tryParse(relato['id'].toString());

    if (id == null) {
      showMessage('Não foi possível identificar este relato.');
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Excluir relato?'),
        content: const Text(
          'Tem certeza de que deseja excluir esta ocorrência? '
          'Essa ação não poderá ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() => relatosExcluindo.add(id));

    try {
      await ApiService.excluirRelato(id);

      if (!mounted) return;

      await carregarRelatos();
      await carregarRelatosMapa();

      if (!mounted) return;

      showMessage('Relato excluído com sucesso!');
    } catch (e) {
      if (!mounted) return;

      showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => relatosExcluindo.remove(id));
      }
    }
  }

  Future<void> carregarRelatosMapa() async {
    if (carregandoRelatosMapa) return;

    setState(() {
      carregandoRelatosMapa = true;
      erroRelatosMapa = null;
    });

    try {
      final dados = await ApiService.listarRelatosMapa();

      if (!mounted) return;

      setState(() {
        relatosMapaBackend = dados;
        carregandoRelatosMapa = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregandoRelatosMapa = false;
        erroRelatosMapa = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    debounceDestino?.cancel();
    destinationController.dispose();
    reportController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    mapController.dispose();
    super.dispose();
  }

  Future<void> routeTo(String value) async {
    if (value.trim().isEmpty) {
      showMessage('Digite um destino.');
      return;
    }

    if (userLocation == null) {
      showMessage('Primeiro, obtenha sua localização pelo GPS.');
      return;
    }

    setState(() {
      destination = value.trim();
      calculandoRota = true;
      erroRota = null;
      rotaPontos = [];
      dadosRota = null;
      page = 2;
    });
    carregarRelatosMapa();
    await salvarHistoricoRota(destination);

    FocusManager.instance.primaryFocus?.unfocus();

    try {
      // 1. Buscar coordenadas do destino
      final coordenadas = await ApiService.buscarCoordenadasDestino(
        destination,
      );

      final latitudeDestino = coordenadas['latitude']!;
      final longitudeDestino = coordenadas['longitude']!;

      // 2. Calcular rota no Django
      final resultado = await ApiService.calcularRota(
        origemLatitude: userLocation!.latitude,
        origemLongitude: userLocation!.longitude,
        destinoLatitude: latitudeDestino,
        destinoLongitude: longitudeDestino,
        perfil: bike ? 'ciclista' : 'pedestre',
      );

      // 3. Interpretar GeoJSON
      final geometria = resultado['geometry'];
      final coordenadasRota = geometria['coordinates'] as List;

      final pontos = coordenadasRota.map((coordenada) {
        return LatLng(
          (coordenada[1] as num).toDouble(),
          (coordenada[0] as num).toDouble(),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        destinationLocation = LatLng(latitudeDestino, longitudeDestino);
        rotaPontos = pontos;
        dadosRota = resultado['properties'];
        calculandoRota = false;
      });

      if (mapReady && pontos.isNotEmpty) {
        final limites = LatLngBounds.fromPoints(pontos);
        mapController.fitCamera(
          CameraFit.bounds(bounds: limites, padding: const EdgeInsets.all(60)),
        );
      }
    } catch (e) {
      debugPrint('ERRO AO CALCULAR ROTA: $e');

      if (!mounted) return;

      setState(() {
        calculandoRota = false;
        erroRota = e.toString().replaceFirst('Exception: ', '');
      });

      showMessage('Não foi possível calcular a rota.');
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      tratarBotaoVoltar();
    },
    child: Scaffold(
      body: SafeArea(
        child: verificandoSessao
            ? const Center(child: CircularProgressIndicator(color: neon))
            : switch (page) {
                0 => splash(),
                1 => home(),
                2 => route(),
                3 => navigation(),
                4 => auth(false),
                5 => auth(true),
                6 => profile(),
                7 => reportScreen(),
                8 => historyScreen(),
                _ => home(),
              },
      ),
    ),
  );
  Widget splash() => Stack(
    children: [
      const Positioned.fill(child: DecorativeBackground()),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            const Spacer(flex: 3),
            const Logo(size: 92),
            const SizedBox(height: 20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Rota ',
                  style: TextStyle(fontSize: 39, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Verde',
                  style: TextStyle(
                    fontSize: 39,
                    fontWeight: FontWeight.bold,
                    color: neon,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Encontre rotas mais seguras\npara caminhar ou pedalar\npela cidade.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            const Spacer(flex: 4),
            greenButton('Entrar', () => setState(() => page = 4)),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => setState(() => page = 5),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: neon),
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text(
                'Criar conta',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    ],
  );
  Widget home() => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: panel2,
                    child: Icon(Icons.person, color: neon),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Olá, ${userName.toLowerCase() == 'visitante' ? 'visitante' : userName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () =>
                        showMessage('Você não tem novas notificações.'),
                    icon: const Icon(Icons.notifications_none),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              const Text(
                'Para onde você quer ir?',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),

              Container(
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: neon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: destinationController,
                        onChanged: buscarSugestoes,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Digite o destino',
                          hintStyle: TextStyle(color: muted),
                          border: InputBorder.none,
                        ),
                        onSubmitted: routeTo,
                      ),
                    ),
                    IconButton(
                      onPressed: () => routeTo(destinationController.text),
                      icon: const Icon(Icons.arrow_forward, color: neon),
                    ),
                  ],
                ),
              ),

              if (buscandoSugestoes)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(
                    color: neon,
                    backgroundColor: panel,
                  ),
                ),

              if (sugestoesDestino.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: neon.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < sugestoesDestino.length; i++) ...[
                        ListTile(
                          leading: const Icon(
                            Icons.location_on_outlined,
                            color: neon,
                          ),
                          title: Text(
                            sugestoesDestino[i]['nome'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            sugestoesDestino[i]['endereco'] ?? '',
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                          onTap: () {
                            final selecionado = sugestoesDestino[i];

                            setState(() {
                              destinationController.text = selecionado['nome'];
                              destination = selecionado['nome'];
                              sugestoesDestino = [];
                              buscandoSugestoes = false;
                              requisicaoSugestoes++;
                            });

                            debounceDestino?.cancel();
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                        ),
                        if (i < sugestoesDestino.length - 1)
                          const Divider(height: 1, color: panel2),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 22),
              modePicker(),
              const SizedBox(height: 30),
              const Text(
                'Rotas recentes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Material(
                color: panel,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final item in recent)
                      ListTile(
                        leading: const Icon(
                          Icons.history,
                          color: Colors.white70,
                        ),
                        title: Text(item, style: const TextStyle(fontSize: 14)),
                        subtitle: const Text(
                          'Visualizar rota demonstrativa',
                          style: TextStyle(fontSize: 11, color: muted),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: muted),
                        onTap: () => routeTo(item),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomBar(),
    ],
  );
  // O mapa ocupa toda a tela; os controles ficam em camadas por cima dele.
  Widget route() => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxHeight < 620;
      return Stack(
        children: [
          Positioned.fill(child: osmMap()),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(12, compact ? 6 : 12, 12, 12),
              decoration: const BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => page = 1),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            smallLocation(
                              Icons.circle,
                              userLocation == null
                                  ? 'Sua localização (GPS pendente)'
                                  : 'Sua localização (GPS ativo)',
                            ),
                            const SizedBox(height: 6),
                            smallLocation(Icons.location_on, destination),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => showMessage(
                          'Inversão de origem e destino disponível com GPS.',
                        ),
                        icon: const Icon(Icons.swap_vert),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: modePicker(),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: compact ? 188 : 205,
            child: Column(
              children: [
                mapAction(Icons.my_location, onTap: locateUser),
                const SizedBox(height: 9),
                mapAction(Icons.add, onTap: () => changeZoom(1)),
                const SizedBox(height: 9),
                mapAction(Icons.remove, onTap: () => changeZoom(-1)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20,
                compact ? 12 : 16,
                20,
                compact ? 12 : 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF062B23),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  greenButton(
                    'Visualizar mapa ampliado',
                    () => setState(() => page = 3),
                    icon: Icons.map_outlined,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
  String distanciaFormatada() {
    final distancia = dadosRota?['distancia_m'];

    if (distancia is! num) {
      return 'Distância indisponível';
    }

    final metros = distancia.toDouble();

    if (metros < 1000) {
      return '${metros.round()} m';
    }

    return '${(metros / 1000).toStringAsFixed(2).replaceAll('.', ',')} km';
  }

  Widget navigation() => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxHeight < 620;
      return Stack(
        children: [
          Positioned.fill(child: osmMap()),
          Positioned(
            left: 14,
            right: 14,
            top: 12,
            child: Container(
              padding: EdgeInsets.all(compact ? 12 : 17),
              decoration: BoxDecoration(
                color: const Color(0xFF07543B),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.map_outlined, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Distância do percurso',
                          style: TextStyle(fontSize: 13),
                        ),
                        Text(
                          distanciaFormatada(),
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: compact ? 110 : 130,
            child: Column(
              children: [
                mapAction(
                  sound ? Icons.volume_up : Icons.volume_off,
                  onTap: () => setState(() => sound = !sound),
                ),
                const SizedBox(height: 10),
                mapAction(
                  Icons.settings_outlined,
                  onTap: () =>
                      showMessage('Navegação em modo de demonstração.'),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              color: bg,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Percurso calculado',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${distanciaFormatada()} • ${bike ? 'Bicicleta' : 'A pé'}',
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => page = 2);
                      carregarRelatosMapa();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                    ),
                    child: const Text('Voltar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
  // Centro inicial demonstrativo: Belém, Pará. Não é a localização do usuário.
  static const LatLng initialMapCenter = LatLng(-1.4558, -48.4902);
  double currentZoom = 13;

  void changeZoom(double delta) {
    currentZoom = (mapController.camera.zoom + delta).clamp(3.0, 18.0);
    mapController.move(mapController.camera.center, currentZoom);
  }

  Widget osmMap() => FlutterMap(
    mapController: mapController,
    options: MapOptions(
      initialCenter: initialMapCenter,
      onMapReady: () {
        mapReady = true;
        if (userLocation != null) mapController.move(userLocation!, 16);
      },
      initialZoom: 13,
      minZoom: 3,
      maxZoom: 18,
    ),
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'br.com.rotaverde.app',
      ),
      if (rotaPontos.length > 1)
        PolylineLayer(
          polylines: [
            Polyline(points: rotaPontos, strokeWidth: 5, color: neon),
          ],
        ),
      if (userLocation != null)
        MarkerLayer(
          markers: [
            Marker(
              point: userLocation!,
              width: 48,
              height: 48,
              child: const Icon(
                Icons.my_location,
                color: Colors.lightBlueAccent,
                size: 38,
              ),
            ),
          ],
        ),

      if (destinationLocation != null)
        MarkerLayer(
          markers: [
            Marker(
              point: destinationLocation!,
              width: 48,
              height: 48,
              child: Icon(Icons.location_on, color: neon, size: 42),
            ),
          ],
        ),

      // Marcadores das ocorrências comunitárias
      if (relatosMapaBackend.isNotEmpty)
        MarkerLayer(
          markers: relatosMapaBackend
              .where((relato) {
                final localizacao = relato['localizacao'];

                return localizacao is Map &&
                    localizacao['latitude'] is num &&
                    localizacao['longitude'] is num;
              })
              .map((relato) {
                final localizacao = Map<String, dynamic>.from(
                  relato['localizacao'] as Map,
                );

                return Marker(
                  point: LatLng(
                    (localizacao['latitude'] as num).toDouble(),
                    (localizacao['longitude'] as num).toDouble(),
                  ),
                  width: 42,
                  height: 42,
                  child: GestureDetector(
                    onTap: () {
                      final autor = relato['autor'];
                      final nomeAutor = autor is Map
                          ? autor['nome']?.toString() ?? 'Usuário'
                          : 'Usuário';

                      final data = DateTime.tryParse(
                        relato['criado_em']?.toString() ?? '',
                      );

                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: panel,
                          title: Text(
                            relato['categoria_display']?.toString() ??
                                'Ocorrência',
                            style: const TextStyle(color: Colors.white),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                relato['descricao']?.toString() ??
                                    'Sem descrição.',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Registrado por: $nomeAutor',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                data != null
                                    ? 'Data: ${data.toLocal().day.toString().padLeft(2, '0')}/${data.toLocal().month.toString().padLeft(2, '0')}/${data.toLocal().year}'
                                    : 'Data não disponível',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Fechar'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.warning_rounded,
                      color: Colors.orangeAccent,
                      size: 34,
                    ),
                  ),
                );
              })
              .toList(),
        ),
      // Atribuição obrigatória, visível acima dos painéis inferiores.
      const Positioned(
        left: 8,
        bottom: 220,
        child: ColoredBox(
          color: Color(0xDD031B17),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: Text(
              '© OpenStreetMap contributors',
              style: TextStyle(color: Colors.white, fontSize: 10),
            ),
          ),
        ),
      ),
    ],
  );

  Widget smallLocation(IconData icon, String text) => Container(
    height: 35,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(icon, size: 14, color: neon),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
  Widget fieldBox(IconData icon, String text, {VoidCallback? onTap}) => InkWell(
    onTap: onTap,
    child: Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: neon),
          const SizedBox(width: 15),
          Text(text, style: const TextStyle(color: muted)),
        ],
      ),
    ),
  );
  Widget modePicker() => Row(
    children: [
      Expanded(
        child: mode(
          Icons.directions_walk,
          'A pé',
          !bike,
          () => setState(() => bike = false),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: mode(
          Icons.directions_bike,
          'Bicicleta',
          bike,
          () => setState(() => bike = true),
        ),
      ),
    ],
  );
  Widget mode(IconData icon, String label, bool active, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: active ? neon : panel,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: active ? Colors.black : Colors.white, size: 20),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.black : Colors.white,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
  Widget greenButton(
    String label,
    VoidCallback onTap, {
    IconData? icon,
  }) => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: neon,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon), const SizedBox(width: 9)],
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );
  Widget mapAction(IconData icon, {VoidCallback? onTap}) => Material(
    color: bg,
    shape: const CircleBorder(),
    child: IconButton(
      onPressed:
          onTap ??
          () => showMessage(
            'Mapa OpenStreetMap. GPS e rotas serão integrados depois.',
          ),
      icon: Icon(icon, color: Colors.white),
    ),
  );
  Widget bottomBar() => Container(
    height: 72,
    decoration: const BoxDecoration(color: Color(0xFF062720)),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        navItem(Icons.home, 'Início', 0),
        navItem(Icons.map_outlined, 'Mapa', 1),
        navItem(Icons.add_box_outlined, 'Reportar', 2),
        navItem(Icons.person_outline, 'Perfil', 3),
      ],
    ),
  );
  Widget navItem(IconData icon, String label, int index) => InkWell(
    onTap: () {
      setState(() {
        tab = index;
        page = switch (index) {
          1 => 2,
          2 => 7,
          3 => 6,
          _ => 1,
        };
      });

      // Atualiza os relatos sempre que a aba Mapa for aberta.
      if (index == 1) {
        carregarRelatosMapa();
      }
    },
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: tab == index ? neon : muted),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: tab == index ? neon : muted),
        ),
      ],
    ),
  );

  Widget screenHeader(String title, {int back = 1}) => Row(
    children: [
      IconButton(
        onPressed: () => setState(() => page = back),
        icon: const Icon(Icons.arrow_back, color: neon),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );

  InputDecoration formDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: muted),
    prefixIcon: Icon(icon, color: neon),
    filled: true,
    fillColor: panel,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 15),
  );

  Widget auth(bool registering) => Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -.7),
        radius: 1.4,
        colors: [Color(0xFF075039), bg],
      ),
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          screenHeader(registering ? 'Criar conta' : 'Entrar', back: 0),
          const SizedBox(height: 35),
          const Center(child: Logo(size: 82)),
          const SizedBox(height: 20),
          Center(
            child: Text(
              registering
                  ? 'Faça parte do Rota Verde'
                  : 'Bem-vindo ao Rota Verde',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 35),
          if (registering) ...[
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: formDecoration('Nome completo', Icons.person_outline),
            ),
            const SizedBox(height: 14),
          ],
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: formDecoration('E-mail', Icons.mail_outline),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: formDecoration('Senha', Icons.lock_outline),
          ),
          const SizedBox(height: 25),
          greenButton(registering ? 'Criar conta' : 'Entrar', () async {
            final email = emailController.text.trim();
            final senha = passwordController.text;
            final nome = nameController.text.trim();

            if (!email.contains('@') ||
                senha.length < 8 ||
                (registering && nome.isEmpty)) {
              showMessage(
                'Informe ${registering ? 'nome, ' : ''}'
                'e-mail válido e senha de pelo menos 8 caracteres.',
              );
              return;
            }

            try {
              if (registering) {
                await ApiService.cadastrar(
                  nome: nome,
                  email: email,
                  senha: senha,
                );

                if (!mounted) return;

                setState(() {
                  emailController.text = email;
                  passwordController.clear();
                  page = 4;
                });

                showMessage('Cadastro realizado! Faça login para continuar.');
              } else {
                final dados = await ApiService.login(
                  email: email,
                  senha: senha,
                );

                if (dados['access'] == null) {
                  throw Exception('O servidor não retornou o token de acesso.');
                }

                if (!mounted) return;

                setState(() {
                  userEmail = email;
                  userName = email.split('@').first;
                  page = 1;
                  tab = 0;
                });
                await carregarHistoricoRotas();

                passwordController.clear();

                showMessage('Login realizado com sucesso!');
              }
            } catch (e) {
              if (!mounted) return;

              showMessage(e.toString().replaceFirst('Exception: ', ''));
            }
          }, icon: Icons.arrow_forward),
          const SizedBox(height: 15),
          Center(
            child: TextButton(
              onPressed: () => setState(() => page = registering ? 4 : 5),
              child: Text(
                registering
                    ? 'Já tem conta? Entrar'
                    : 'Não tem conta? Cadastre-se',
                style: const TextStyle(color: neon),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => setState(() {
                userName = 'Visitante';
                userEmail = '';
                page = 1;
              }),
              child: const Text(
                'Continuar como visitante',
                style: TextStyle(color: muted),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget profile() => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              screenHeader('Meu perfil'),
              const SizedBox(height: 25),
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 42,
                      backgroundColor: panel2,
                      child: Icon(Icons.person, size: 46, color: neon),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      userEmail.isEmpty ? 'Modo visitante' : userEmail,
                      style: const TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              infoTile(
                Icons.my_location,
                'Minha localização',
                locating
                    ? 'Buscando sua localização...'
                    : userLocation == null
                    ? 'Localização não identificada. Toque para tentar novamente.'
                    : 'Localização identificada. Toque para atualizar.',
                onTap: locateUser,
              ),
              const SizedBox(height: 10),

              infoTile(
                Icons.shield_outlined,
                'Relatos nesta sessão',
                '${reports.length} ocorrência(s)',
              ),
              const SizedBox(height: 10),
              infoTile(
                Icons.history,
                'Histórico de ocorrências',
                'Visualizar relatos',
                onTap: () {
                  setState(() => page = 8);
                  carregarRelatos();
                },
              ),
              const SizedBox(height: 10),
              infoTile(
                Icons.edit_outlined,
                'Editar nome',
                'Alterar nome exibido',
                onTap: editName,
              ),
              const SizedBox(height: 10),
              infoTile(
                Icons.logout,
                'Sair',
                'Voltar à tela inicial',
                onTap: () async {
                  await ApiService.logout();

                  if (!mounted) return;

                  setState(() {
                    userName = 'Visitante';
                    userEmail = '';
                    page = 0;
                    tab = 0;
                  });
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Os dados são apenas demonstrativos e não são sincronizados.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      bottomBar(),
    ],
  );

  Widget infoTile(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) => Material(
    color: panel,
    borderRadius: BorderRadius.circular(16),
    child: ListTile(
      leading: Icon(icon, color: neon),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: muted, fontSize: 12),
      ),
      trailing: onTap == null
          ? null
          : const Icon(Icons.chevron_right, color: muted),
      onTap: onTap,
    ),
  );

  void editName() {
    nameController.text = userName == 'Visitante' ? '' : userName;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Editar nome'),
        content: TextField(
          controller: nameController,
          decoration: formDecoration('Seu nome', Icons.person_outline),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                setState(() => userName = nameController.text.trim());
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Salvar', style: TextStyle(color: neon)),
          ),
        ],
      ),
    );
  }

  Future<void> abrirSeletorLocalizacao() async {
    LatLng pontoAtual =
        localizacaoOcorrenciaSelecionada ??
        userLocation ??
        const LatLng(-1.4558, -48.5039);

    final selecionado = await showDialog<LatLng>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialogo) {
            return AlertDialog(
              title: const Text('Selecionar localização'),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: pontoAtual,
                    initialZoom: 15,
                    onTap: (tapPosition, ponto) {
                      atualizarDialogo(() {
                        pontoAtual = ponto;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'br.com.rotaverde.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: pontoAtual,
                          width: 45,
                          height: 45,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 45,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, pontoAtual);
                  },
                  child: const Text('Confirmar localização'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selecionado != null && mounted) {
      setState(() {
        localizacaoOcorrenciaSelecionada = selecionado;
      });
    }
  }

  Widget reportScreen() => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              screenHeader('Reportar ocorrência'),
              const SizedBox(height: 12),
              const Text(
                'Ajude a identificar pontos de atenção no trajeto.',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 28),
              const Text(
                'Tipo de ocorrência',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: reportType,
                    isExpanded: true,
                    dropdownColor: panel,
                    items:
                        [
                              'Buraco na via',
                              'Iluminação insuficiente',
                              'Obstáculo na via',
                              'Risco de assalto',
                              'Acidente',
                              'Alagamento',
                              'Outro',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => reportType = value);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Descrição',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reportController,
                maxLines: 5,
                maxLength: 500,
                decoration: formDecoration(
                  'Descreva o que aconteceu...',
                  Icons.edit_note,
                ),
              ),
              const SizedBox(height: 15),

              const Text(
                'Localização da ocorrência',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              greenButton(
                'Selecionar localização no mapa',
                abrirSeletorLocalizacao,
                icon: Icons.location_on_outlined,
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    localizacaoOcorrenciaSelecionada = null;
                  });

                  locateUser();
                },
                icon: const Icon(Icons.my_location, color: neon),
                label: const Text(
                  'Usar minha localização atual (GPS)',
                  style: TextStyle(color: neon),
                ),
              ),

              const SizedBox(height: 10),

              if (localizacaoOcorrenciaSelecionada != null)
                Text(
                  'Local selecionado: '
                  '${localizacaoOcorrenciaSelecionada!.latitude.toStringAsFixed(6)}, '
                  '${localizacaoOcorrenciaSelecionada!.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(color: neon, fontSize: 12),
                )
              else
                const Text(
                  'Nenhum local selecionado manualmente. Você poderá usar o GPS.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              const SizedBox(height: 24),
              greenButton('Registrar ocorrência', () async {
                final description = reportController.text.trim();

                if (description.length < 10) {
                  showMessage(
                    'Descreva a ocorrência com pelo menos 10 caracteres.',
                  );
                  return;
                }

                final localizacao =
                    localizacaoOcorrenciaSelecionada ?? userLocation;

                if (localizacao == null) {
                  showMessage(
                    'Selecione um local no mapa ou obtenha sua localização pelo GPS.',
                  );
                  return;
                }
                final categorias = {
                  'Buraco na via': 'buraco',
                  'Iluminação insuficiente': 'iluminacao',
                  'Obstáculo na via': 'obstaculo',
                  'Risco de assalto': 'assalto',
                  'Acidente': 'acidente',
                  'Alagamento': 'alagamento',
                  'Outro': 'outro',
                };

                try {
                  await ApiService.enviarRelato(
                    categoria: categorias[reportType]!,
                    descricao: description,
                    latitude: localizacao.latitude,
                    longitude: localizacao.longitude,
                  );
                  if (!mounted) return;

                  setState(() {
                    reports.insert(0, '$reportType — $description');
                    reportController.clear();
                    localizacaoOcorrenciaSelecionada = null;
                    page = 8;
                  });

                  await carregarRelatos();

                  showMessage('Ocorrência registrada com sucesso!');
                } catch (e) {
                  if (!mounted) return;

                  showMessage(e.toString().replaceFirst('Exception: ', ''));
                }
              }, icon: Icons.shield_outlined),
            ],
          ),
        ),
      ),
      bottomBar(),
    ],
  );

  Widget relatoTile(Map<String, dynamic> item) {
    final id = int.tryParse(item['id'].toString());
    final excluindo = id != null && relatosExcluindo.contains(id);

    return Material(
      color: panel,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        leading: const Icon(Icons.report_outlined, color: neon),
        title: Text(
          item['categoria_display']?.toString() ??
              item['categoria']?.toString() ??
              'Ocorrência',
        ),
        subtitle: Text(
          item['descricao']?.toString() ?? 'Sem descrição',
          style: const TextStyle(color: muted, fontSize: 12),
        ),
        trailing: id == null
            ? null
            : excluindo
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: neon, strokeWidth: 2),
              )
            : IconButton(
                tooltip: 'Excluir relato',
                onPressed: () => excluirRelato(item),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
      ),
    );
  }

  Widget historyScreen() => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              screenHeader('Histórico', back: 6),
              const SizedBox(height: 18),
              const Text(
                'Ocorrências registradas nesta sessão',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 18),
              if (carregandoRelatos)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(color: neon),
                  ),
                )
              else if (erroRelatos != null)
                Center(
                  child: Column(
                    children: [
                      Text(
                        erroRelatos!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: carregarRelatos,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                )
              else if (relatosBackend.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 35),
                  child: Center(
                    child: Text(
                      'Nenhuma ocorrência registrada ainda.',
                      style: TextStyle(color: muted),
                    ),
                  ),
                )
              else
                for (final item in relatosBackend) ...[
                  relatoTile(item),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 25),
              const Text(
                'Rotas recentes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Nenhuma rota calculada ainda.',
                      style: TextStyle(color: muted),
                    ),
                  ),
                )
              else
                for (final item in recent) ...[
                  infoTile(
                    Icons.route_outlined,
                    item,
                    'Destino salvo no histórico',
                    onTap: () => routeTo(item),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
      bottomBar(),
    ],
  );
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: const Color(0xFF103A35),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, required this.size});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: LogoPainter()),
  );
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = neon
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .065
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    final pin = Path()
      ..moveTo(w * .5, h * .94)
      ..cubicTo(w * .29, h * .72, w * .13, h * .57, w * .13, h * .36)
      ..cubicTo(w * .13, -h * .05, w * .87, -h * .05, w * .87, h * .36)
      ..cubicTo(w * .87, h * .57, w * .71, h * .72, w * .5, h * .94);
    canvas.drawPath(pin, p);
    final leaf = Path()
      ..moveTo(w * .46, h * .65)
      ..quadraticBezierTo(w * .31, h * .30, w * .73, h * .30)
      ..quadraticBezierTo(w * .72, h * .63, w * .46, h * .65);
    canvas.drawPath(leaf, Paint()..color = neon);
    canvas.drawLine(
      Offset(w * .43, h * .70),
      Offset(w * .64, h * .39),
      Paint()
        ..color = bg
        ..strokeWidth = w * .035,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DecorativeBackground extends StatelessWidget {
  const DecorativeBackground({super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -.3),
        radius: 1.2,
        colors: [Color(0xFF07432B), bg, Color(0xFF01110E)],
      ),
    ),
  );
}
