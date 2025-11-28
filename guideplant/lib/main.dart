import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';

class Planta {
  final String nombre;
  final String nombreCientifico;
  final String descripcion;
  final String imagen;
  final String cuidados;

  Planta({
    required this.nombre,
    required this.nombreCientifico,
    required this.descripcion,
    required this.imagen,
    required this.cuidados,
  });

  factory Planta.fromJson(Map<String, dynamic> json) {
    return Planta(
      nombre: json['nombre'] ?? 'Desconocido',
      nombreCientifico: json['nombre_cientifico'] ?? 'Desconocido',
      descripcion: json['descripcion'] ?? 'Sin descripción',
      imagen: json['imagen'] ?? '',
      cuidados: json['cuidados'] ?? 'Sin información',
    );
  }
}

class PlantasProvider extends ChangeNotifier {
  List<Planta> _plantas = [];
  bool _isLoading = true;
  String _errorMessage = '';

  List<Planta> get plantas => _plantas;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> cargarPlantas() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1)); 

      final String jsonString = await rootBundle.loadString('lib/assets/plantas.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      _plantas = jsonList.map((json) => Planta.fromJson(json)).toList();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar los datos: $e';
    }
    notifyListeners();
  }
}

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlantasProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Guía de Plantas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(backgroundColor: Colors.green),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: const AppBarTheme(backgroundColor: Colors.teal),
      ),
      themeMode: themeProvider.themeMode,
      home: const ListaPlantasScreen(),
    );
  }
}

class ListaPlantasScreen extends StatefulWidget {
  const ListaPlantasScreen({super.key});

  @override
  State<ListaPlantasScreen> createState() => _ListaPlantasScreenState();
}

class _ListaPlantasScreenState extends State<ListaPlantasScreen> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PlantasProvider>(context, listen: false).cargarPlantas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final plantasProvider = Provider.of<PlantasProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guía de Plantas'),
        actions: [
          Row(
            children: [
              const Icon(Icons.wb_sunny),
              Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
              const Icon(Icons.nightlight_round),
              const SizedBox(width: 8),
            ],
          )
        ],
      ),
      body: _buildBody(plantasProvider),
    );
  }

  Widget _buildBody(PlantasProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 50),
            Text(provider.errorMessage),
            ElevatedButton(
              onPressed: provider.cargarPlantas,
              child: const Text('Reintentar'),
            )
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.plantas.length,
      padding: const EdgeInsets.all(10),
      itemBuilder: (context, index) {
        final planta = provider.plantas[index];
        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(planta.imagen),
              radius: 30,
              onBackgroundImageError: (_, __) => const Icon(Icons.image_not_supported),
            ),
            title: Text(
              planta.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Text(planta.nombreCientifico, style: const TextStyle(fontStyle: FontStyle.italic)),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetallePlantaScreen(planta: planta),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class DetallePlantaScreen extends StatelessWidget {
  final Planta planta;

  const DetallePlantaScreen({super.key, required this.planta});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(planta.nombre),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: 250,
              child: Image.network(
                planta.imagen,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => 
                  const Center(child: Icon(Icons.broken_image, size: 100, color: Colors.grey)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    planta.nombre,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    planta.nombreCientifico,
                    style: const TextStyle(
                      fontSize: 18, 
                      fontStyle: FontStyle.italic, 
                      color: Colors.grey
                    ),
                  ),
                  const Divider(height: 30),
                  
                  _buildSectionTitle(context, 'Descripción'),
                  Text(
                    planta.descripcion,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle(context, 'Cuidados'),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.withOpacity(0.3))
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.water_drop, color: Colors.blue),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            planta.cuidados,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}