import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/voice_test_screen.dart';

// ==================================================
// TALKIE — v0.0.2
// Interfaz multiplataforma
// ==================================================

const background = Color(0xFF0D1117);
const surface = Color(0xFF161B22);
const border = Color(0xFF252D38);
const green = Color(0xFF10B981);
const transmitGreen = Color(0xFF00E676);
const blue = Color(0xFF3B82F6);
const orange = Color(0xFFFF9800);
const red = Color(0xFFEF4444);
const textPrimary = Color(0xFFF1F5F9);
const textSecondary = Color(0xFF94A3B8);

void main() {
  runApp(const TalkieApp());
}

// ==================================================
// APLICACIÓN Y TEMA
// ==================================================

class TalkieApp extends StatelessWidget {
  const TalkieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Talkie',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: textPrimary,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        dividerColor: border,
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surface,
          indicatorColor: green.withValues(alpha: 0.15),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: background,
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: green),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ==================================================
// MODELOS
// ==================================================

class TalkieContact {
  final String name;
  final String pin;
  final bool online;

  const TalkieContact(this.name, this.pin, this.online);
}

class TalkieGroup {
  final String name;
  final List<String> members;

  const TalkieGroup(this.name, this.members);
}

class CallRecord {
  final String name;
  final String type;
  final DateTime date;
  final Duration duration;

  const CallRecord(this.name, this.type, this.date, this.duration);
}

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
  }

  return '$minutes:$seconds';
}

// ==================================================
// COMPONENTES REUTILIZABLES
// ==================================================

class TalkieLogo extends StatelessWidget {
  final double size;

  const TalkieLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: green.withValues(alpha: 0.35)),
      ),
      child: Icon(Icons.graphic_eq_rounded, size: size * 0.56, color: green),
    );
  }
}

class TalkieCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const TalkieCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

class StatusDot extends StatelessWidget {
  final Color color;

  const StatusDot({super.key, this.color = green});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class ContactAvatar extends StatelessWidget {
  final String name;
  final bool group;
  final double radius;

  const ContactAvatar({
    super.key,
    required this.name,
    this.group = false,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: green.withValues(alpha: 0.12),
      foregroundColor: green,
      child: group
          ? Icon(Icons.groups_rounded, size: radius)
          : Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(
                fontSize: radius * 0.85,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }
}

// ==================================================
// INICIO DE SESIÓN
// ==================================================

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                children: [
                  const TalkieLogo(size: 96),
                  const SizedBox(height: 28),
                  const Text(
                    'talkie.',
                    style: TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Presiona. Habla. Conecta.',
                    style: TextStyle(color: textSecondary, fontSize: 17),
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    'Comunicación instantánea.',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Mantente conectado con las personas '
                    'que realmente importan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.login_rounded),
                      label: const Text('Simular acceso con Google'),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sin contraseñas. Sin complicaciones.',
                    style: TextStyle(color: textSecondary),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const VoiceTestScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings_input_antenna),
                    label: const Text('Prueba de voz real'),
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    'TALKIE  •  v0.0.2 ALPHA\n'
                    'Entorno de demostración',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 11,
                      letterSpacing: 1.5,
                      height: 1.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// PANTALLA PRINCIPAL
// ==================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  bool sounds = true;
  bool vibration = true;
  bool notifications = true;

  String search = '';

  final contacts = <TalkieContact>[
    const TalkieContact('Ana', 'AN8K21', true),
    const TalkieContact('Carlos', 'CR7B92', true),
    const TalkieContact('Mamá', 'MA3F76', true),
    const TalkieContact('Papá', 'PA9H31', false),
  ];

  final demoDirectory = <TalkieContact>[
    const TalkieContact('Daniel', 'DA5R10', true),
    const TalkieContact('Laura', 'LA2T84', true),
    const TalkieContact('Miguel', 'MI6P42', false),
  ];

  final groups = <TalkieGroup>[
    const TalkieGroup('Familia', ['Ana', 'Carlos', 'Mamá', 'Papá']),
    const TalkieGroup('Hermanos', ['Ana', 'Carlos']),
  ];

  final history = <CallRecord>[];

  static const destinations = [
    NavigationDestination(
      icon: Icon(Icons.people_outline_rounded),
      selectedIcon: Icon(Icons.people_rounded),
      label: 'Contactos',
    ),
    NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups_rounded),
      label: 'Grupos',
    ),
    NavigationDestination(
      icon: Icon(Icons.history_rounded),
      label: 'Historial',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Perfil',
    ),
  ];

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> openRadio(
    String name, {
    bool group = false,
    bool incoming = false,
    int participants = 2,
  }) async {
    final result = await Navigator.push<CallRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => RadioScreen(
          name: name,
          group: group,
          incoming: incoming,
          participants: participants,
          sounds: sounds,
          vibration: vibration,
        ),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() => history.insert(0, result));
    }
  }

  Future<void> addContact() async {
    final controller = TextEditingController();
    String? error;

    final result = await showDialog<TalkieContact>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Agregar contacto'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Introduce el PIN de la persona '
                    'que quieres agregar.',
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    maxLength: 6,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'PIN de Talkie',
                      hintText: 'DA5R10',
                      prefixIcon: const Icon(Icons.tag),
                      errorText: error,
                    ),
                  ),
                  const Text(
                    'PIN de prueba: DA5R10, LA2T84 o MI6P42',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    final pin = controller.text.trim().toUpperCase();

                    if (contacts.any((item) => item.pin == pin)) {
                      updateDialog(() {
                        error = 'Este contacto ya existe';
                      });
                      return;
                    }

                    final matches = demoDirectory.where(
                      (item) => item.pin == pin,
                    );

                    if (matches.isEmpty) {
                      updateDialog(() {
                        error = 'PIN no encontrado';
                      });
                      return;
                    }

                    Navigator.pop(dialogContext, matches.first);
                  },
                  child: const Text('Agregar'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (!mounted || result == null) return;

    setState(() => contacts.add(result));
    message('Contacto agregado');
  }

  Future<void> createGroup() async {
    final controller = TextEditingController();
    final selected = <String>{};

    final result = await showDialog<TalkieGroup>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Nuevo grupo'),
              content: SizedBox(
                width: 380,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: controller,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del grupo',
                          prefixIcon: Icon(Icons.groups_rounded),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Selecciona los integrantes'),
                      ...contacts.map(
                        (contact) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(contact.name),
                          value: selected.contains(contact.name),
                          onChanged: (value) {
                            updateDialog(() {
                              if (value == true) {
                                selected.add(contact.name);
                              } else {
                                selected.remove(contact.name);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = controller.text.trim();

                    if (name.isEmpty || selected.isEmpty) return;

                    Navigator.pop(
                      dialogContext,
                      TalkieGroup(name, selected.toList()),
                    );
                  },
                  child: const Text('Crear grupo'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (!mounted || result == null) return;

    setState(() => groups.add(result));
    message('Grupo creado');
  }

  Future<void> simulateIncomingCall() async {
    if (sounds) {
      playDemoSound();
    }

    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TalkieLogo(size: 72),
              const SizedBox(height: 24),
              const Text(
                'LLAMADA ENTRANTE',
                style: TextStyle(color: green, letterSpacing: 2, fontSize: 12),
              ),
              const SizedBox(height: 16),
              const ContactAvatar(name: 'Carlos', radius: 38),
              const SizedBox(height: 16),
              const Text(
                'Carlos',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Text('CR7B92', style: TextStyle(color: textSecondary)),
              const SizedBox(height: 12),
              const Text('Solicita una conexión PTT'),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      child: const Text('Rechazar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      child: const Text('Aceptar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;

    if (accepted == true) {
      await openRadio('Carlos', incoming: true);
    } else {
      setState(() {
        history.insert(
          0,
          CallRecord('Carlos', 'Rechazada', DateTime.now(), Duration.zero),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 760;

    final pages = [contactsPage(), groupsPage(), historyPage(), profilePage()];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            TalkieLogo(size: 36),
            SizedBox(width: 12),
            Text(
              'talkie.',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.5,
              ),
            ),
          ],
        ),
        actions: [
          const StatusDot(),
          const SizedBox(width: 7),
          const Text('En línea', style: TextStyle(color: green, fontSize: 12)),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Simular llamada entrante',
            onPressed: simulateIncomingCall,
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (desktop) ...[
            NavigationRail(
              backgroundColor: surface,
              selectedIndex: selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
              },
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded),
                  label: Text('Contactos'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups_rounded),
                  label: Text('Grupos'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.history_rounded),
                  label: Text('Historial'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Perfil'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: pages[selectedIndex],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              destinations: destinations,
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
              },
            ),
    );
  }

  Widget pageHeader(String title, String subtitle, {Widget? action}) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(color: textSecondary)),
            ],
          ),
        ),
        ?action,
      ],
    );
  }

  // ------------------------------------------------
  // CONTACTOS
  // ------------------------------------------------

  Widget contactsPage() {
    final visibleContacts = contacts.where((contact) {
      return contact.name.toLowerCase().contains(search.toLowerCase()) ||
          contact.pin.toLowerCase().contains(search.toLowerCase());
    }).toList();

    final online = contacts.where((contact) => contact.online).length;

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        pageHeader(
          'Contactos',
          '$online contactos disponibles',
          action: FilledButton(
            onPressed: addContact,
            child: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          onChanged: (value) {
            setState(() => search = value);
          },
          decoration: const InputDecoration(
            hintText: 'Buscar por nombre o PIN',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'TU RED',
          style: TextStyle(
            color: textSecondary,
            fontSize: 11,
            letterSpacing: 1.7,
          ),
        ),
        const SizedBox(height: 12),
        if (visibleContacts.isEmpty)
          const TalkieCard(child: Text('No se encontraron contactos')),
        ...visibleContacts.map(
          (contact) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TalkieCard(
              padding: const EdgeInsets.all(12),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ContactAvatar(name: contact.name),
                title: Text(
                  contact.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.pin,
                      style: const TextStyle(
                        color: textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        StatusDot(
                          color: contact.online ? green : textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          contact.online ? 'Disponible' : 'Sin conexión',
                          style: TextStyle(
                            fontSize: 11,
                            color: contact.online ? green : textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: IconButton(
                  tooltip: 'Solicitar enlace PTT',
                  style: IconButton.styleFrom(
                    backgroundColor: green.withValues(alpha: 0.12),
                    foregroundColor: green,
                  ),
                  onPressed: () {
                    if (contact.online) {
                      openRadio(contact.name);
                    } else {
                      message('El contacto no está disponible');
                    }
                  },
                  icon: const Icon(Icons.wifi_tethering_rounded),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const TalkieCard(
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: green),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Comparte tu PIN para que otras personas '
                  'puedan encontrarte.',
                  style: TextStyle(color: textSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------
  // GRUPOS
  // ------------------------------------------------

  Widget groupsPage() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        pageHeader(
          'Grupos',
          'Tus canales de comunicación',
          action: FilledButton(
            onPressed: createGroup,
            child: const Icon(Icons.add_rounded),
          ),
        ),
        const SizedBox(height: 24),
        ...groups.map(
          (group) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TalkieCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      ContactAvatar(name: group.name, group: true, radius: 27),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${group.members.length + 1} integrantes',
                              style: const TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.groups_rounded, color: textSecondary),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      group.members.join(' · '),
                      style: const TextStyle(color: textSecondary),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        openRadio(
                          group.name,
                          group: true,
                          participants: group.members.length + 1,
                        );
                      },
                      icon: const Icon(Icons.wifi_tethering_rounded),
                      label: const Text('Solicitar enlace grupal'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------
  // HISTORIAL
  // ------------------------------------------------

  Widget historyPage() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        pageHeader(
          'Historial',
          'Tus conversaciones recientes',
          action: IconButton(
            tooltip: 'Limpiar historial',
            onPressed: () {
              setState(() => history.clear());
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ),
        const SizedBox(height: 24),
        if (history.isEmpty)
          const TalkieCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.history_rounded, size: 52, color: textSecondary),
                  SizedBox(height: 16),
                  Text('Todavía no tienes conversaciones'),
                  SizedBox(height: 8),
                  Text(
                    'Tus enlaces PTT aparecerán aquí.',
                    style: TextStyle(color: textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ...history.map(
          (record) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TalkieCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ContactAvatar(
                  name: record.name,
                  group: record.type == 'Grupal',
                ),
                title: Text(record.name),
                subtitle: Text(
                  '${record.type} · '
                  '${record.date.day}/${record.date.month}',
                  style: const TextStyle(color: textSecondary),
                ),
                trailing: Text(
                  formatDuration(record.duration),
                  style: const TextStyle(color: green),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Talkie no almacena grabaciones de tus conversaciones.',
          textAlign: TextAlign.center,
          style: TextStyle(color: textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  // ------------------------------------------------
  // PERFIL Y CONFIGURACIÓN
  // ------------------------------------------------

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        pageHeader('Mi perfil', 'Tu identidad en Talkie'),
        const SizedBox(height: 24),
        TalkieCard(
          child: Column(
            children: [
              const ContactAvatar(name: 'Usuario demo', radius: 40),
              const SizedBox(height: 16),
              const Text(
                'Usuario demo',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Cuenta de demostración',
                style: TextStyle(color: textSecondary),
              ),
              const SizedBox(height: 24),
              const Text(
                'TU PIN PERSONAL',
                style: TextStyle(
                  fontSize: 11,
                  color: textSecondary,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'TK7F2A',
                style: TextStyle(
                  color: green,
                  fontSize: 38,
                  letterSpacing: 5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await Clipboard.setData(
                      const ClipboardData(text: 'TK7F2A'),
                    );
                    if (mounted) message('PIN copiado');
                  } catch (_) {
                    if (mounted) message('No se pudo copiar el PIN');
                  }
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copiar mi PIN'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'PREFERENCIAS',
          style: TextStyle(
            color: textSecondary,
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        TalkieCard(
          padding: const EdgeInsets.all(5),
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_outlined),
                title: const Text('Sonidos de radio'),
                subtitle: const Text('Tonos PTT y alertas'),
                value: sounds,
                onChanged: (value) {
                  setState(() => sounds = value);
                },
              ),
              const Divider(),
              SwitchListTile(
                secondary: const Icon(Icons.vibration_rounded),
                title: const Text('Vibración'),
                value: vibration,
                onChanged: (value) {
                  setState(() => vibration = value);
                },
              ),
              const Divider(),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text('Notificaciones'),
                subtitle: const Text('Preferencia de demostración'),
                value: notifications,
                onChanged: (value) {
                  setState(() => notifications = value);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: red),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
        ),
        const SizedBox(height: 24),
        const Text(
          'Talkie v0.0.2 ALPHA\nAndroid · Web · iOS (futuro)',
          textAlign: TextAlign.center,
          style: TextStyle(color: textSecondary, fontSize: 12, height: 1.8),
        ),
      ],
    );
  }
}

// ==================================================
// SONIDOS DE DEMOSTRACIÓN
// ==================================================

Future<void> playDemoSound() async {
  try {
    await SystemSound.play(SystemSoundType.click);
  } catch (_) {
    // Algunos navegadores no admiten sonidos del sistema.
  }
}

// ==================================================
// MOTOR VISUAL DE RADIO
// ==================================================

enum RadioState { requesting, ready, transmitting, receiving }

// ==================================================
// PANTALLA DE CONVERSACIÓN PTT
// ==================================================

class RadioScreen extends StatefulWidget {
  final String name;
  final bool group;
  final bool incoming;
  final int participants;
  final bool sounds;
  final bool vibration;

  const RadioScreen({
    super.key,
    required this.name,
    required this.group,
    required this.incoming,
    required this.participants,
    required this.sounds,
    required this.vibration,
  });

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> with WidgetsBindingObserver {
  RadioState state = RadioState.requesting;

  Timer? connectionTimer;
  Timer? alertTimer;

  DateTime? connectedAt;
  Duration elapsed = Duration.zero;

  bool requestedWord = false;
  bool remoteRequestedWord = false;
  bool simulateInterruption = false;

  int? activePointer;
  bool keyboardDown = false;

  bool get connected => connectedAt != null;

  String get remoteName =>
      widget.group ? 'Participante del grupo' : widget.name;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    if (widget.incoming) {
      connect();
    }
  }

  @override
  void dispose() {
    connectionTimer?.cancel();
    alertTimer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle != AppLifecycleState.resumed) {
      releaseInput();
    }
  }

  void feedback() {
    if (widget.sounds) {
      playDemoSound();
    }

    if (widget.vibration) {
      HapticFeedback.selectionClick();
    }
  }

  void connect() {
    connectionTimer?.cancel();

    setState(() {
      connectedAt = DateTime.now();
      state = RadioState.ready;
      elapsed = Duration.zero;
    });

    connectionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || connectedAt == null) return;

      setState(() {
        elapsed = DateTime.now().difference(connectedAt!);
      });
    });

    feedback();
  }

  void startTransmission() {
    if (state != RadioState.ready) return;

    setState(() {
      state = RadioState.transmitting;
      remoteRequestedWord = false;
    });

    feedback();

    if (simulateInterruption) {
      alertTimer?.cancel();

      alertTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted || state != RadioState.transmitting) return;

        setState(() {
          remoteRequestedWord = true;
        });

        feedback();
      });
    }
  }

  void stopTransmission() {
    if (state != RadioState.transmitting) return;

    alertTimer?.cancel();

    setState(() {
      state = RadioState.ready;
      remoteRequestedWord = false;
      requestedWord = false;
    });

    feedback();
  }

  void releaseInput() {
    activePointer = null;
    keyboardDown = false;
    stopTransmission();
  }

  void toggleRemoteTransmission() {
    if (state == RadioState.ready) {
      setState(() {
        state = RadioState.receiving;
        requestedWord = false;
      });
      feedback();
    } else if (state == RadioState.receiving) {
      setState(() {
        state = RadioState.ready;
        requestedWord = false;
      });
      feedback();
    }
  }

  void requestWord() {
    if (state != RadioState.receiving) return;

    setState(() {
      requestedWord = !requestedWord;
    });

    if (requestedWord) feedback();
  }

  void endCall() {
    connectionTimer?.cancel();
    alertTimer?.cancel();

    final duration = connectedAt == null
        ? Duration.zero
        : DateTime.now().difference(connectedAt!);

    Navigator.pop(
      context,
      CallRecord(
        widget.name,
        !connected
            ? 'Cancelada'
            : widget.group
            ? 'Grupal'
            : widget.incoming
            ? 'Entrante'
            : 'Saliente',
        DateTime.now(),
        duration,
      ),
    );
  }

  KeyEventResult handleKeyboard(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }

    if (!connected) return KeyEventResult.ignored;

    if (event is KeyDownEvent &&
        state == RadioState.ready &&
        activePointer == null) {
      keyboardDown = true;
      startTransmission();
    }

    if (event is KeyUpEvent && keyboardDown) {
      keyboardDown = false;
      stopTransmission();
    }

    return KeyEventResult.handled;
  }

  Color get stateColor {
    switch (state) {
      case RadioState.requesting:
        return orange;
      case RadioState.ready:
        return green;
      case RadioState.transmitting:
        return transmitGreen;
      case RadioState.receiving:
        return blue;
    }
  }

  String get stateLabel {
    switch (state) {
      case RadioState.requesting:
        return 'SOLICITANDO ENLACE';
      case RadioState.ready:
        return 'CANAL DISPONIBLE';
      case RadioState.transmitting:
        return 'TRANSMITIENDO';
      case RadioState.receiving:
        return 'RECIBIENDO';
    }
  }

  String get stateDescription {
    switch (state) {
      case RadioState.requesting:
        return 'Esperando que acepten la conexión';
      case RadioState.ready:
        return 'Mantén presionado el PTT para hablar';
      case RadioState.transmitting:
        return 'Tu voz está siendo transmitida (simulación)';
      case RadioState.receiving:
        return '$remoteName está hablando';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: handleKeyboard,
      onFocusChange: (hasFocus) {
        if (!hasFocus) releaseInput();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Finalizar enlace',
            onPressed: endCall,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(
            widget.group ? 'Enlace grupal' : 'Enlace privado',
            style: const TextStyle(fontSize: 17),
          ),
          actions: [
            IconButton(
              tooltip: 'Finalizar llamada',
              onPressed: endCall,
              icon: const Icon(Icons.call_end_rounded, color: red),
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                      children: [
                        conversationHeader(),
                        const SizedBox(height: 20),
                        radioStatus(),
                        if (remoteRequestedWord) incomingWordRequest(),
                        const SizedBox(height: 18),
                        demoControls(),
                      ],
                    ),
                  ),
                  if (connected) pttControls() else pendingControls(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------
  // DATOS SUPERIORES DE LA CONVERSACIÓN
  // ------------------------------------------------

  Widget conversationHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: stateColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatusDot(color: stateColor),
              const SizedBox(width: 8),
              Text(
                connected ? 'ENLACE ACTIVO' : 'CONECTANDO',
                style: TextStyle(
                  color: stateColor,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ContactAvatar(name: widget.name, group: widget.group, radius: 37),
        const SizedBox(height: 16),
        Text(
          widget.name,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.group
              ? '${widget.participants} participantes de prueba'
              : 'Comunicación directa PTT',
          textAlign: TextAlign.center,
          style: const TextStyle(color: textSecondary),
        ),
        const SizedBox(height: 18),
        Text(
          formatDuration(elapsed),
          style: const TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w300,
            letterSpacing: 3,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'TIEMPO CONECTADO',
          style: TextStyle(
            color: textSecondary,
            fontSize: 10,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------
  // ESTADO DEL CANAL
  // ------------------------------------------------

  Widget radioStatus() {
    return TalkieCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatusDot(color: stateColor),
              const SizedBox(width: 9),
              Text(
                stateLabel,
                style: TextStyle(
                  color: stateColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(25, (index) {
              final active =
                  state == RadioState.transmitting ||
                  state == RadioState.receiving;

              final height = active
                  ? (10 + ((index * 17) % 36)).toDouble()
                  : 4.0;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 3,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: stateColor.withValues(alpha: active ? 0.8 : 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          Text(
            stateDescription,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------
  // AVISO VISUAL DE SOLICITUD DE PALABRA
  // ------------------------------------------------

  Widget incomingWordRequest() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: orange.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.back_hand_rounded, color: orange, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOLICITUD DE PALABRA',
                  style: TextStyle(
                    color: orange,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text('$remoteName quiere hablar'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------
  // BOTÓN PTT INFERIOR
  // ------------------------------------------------

  Widget pttControls() {
    final transmitting = state == RadioState.transmitting;
    final receiving = state == RadioState.receiving;
    final available = state == RadioState.ready;

    final buttonColor = receiving
        ? blue
        : transmitting
        ? transmitGreen
        : green;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 18),
      decoration: const BoxDecoration(
        color: background,
        border: Border(top: BorderSide(color: border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Solo aparece cuando otra persona está hablando.
          if (receiving) ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: orange,
                backgroundColor: orange.withValues(alpha: 0.08),
                side: const BorderSide(color: orange),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: requestWord,
              icon: Icon(
                requestedWord
                    ? Icons.check_circle_outline
                    : Icons.back_hand_rounded,
              ),
              label: Text(
                requestedWord
                    ? 'Solicitud enviada · Cancelar'
                    : 'Pedir la palabra',
              ),
            ),
            const SizedBox(height: 12),
          ],

          Semantics(
            label: receiving
                ? 'Canal ocupado'
                : 'Mantener presionado para hablar',
            button: true,
            enabled: available || transmitting,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) {
                if (state != RadioState.ready ||
                    activePointer != null ||
                    keyboardDown) {
                  return;
                }

                activePointer = event.pointer;
                startTransmission();
              },
              onPointerUp: (event) {
                if (activePointer != event.pointer) return;

                activePointer = null;
                stopTransmission();
              },
              onPointerCancel: (event) {
                if (activePointer != event.pointer) return;

                activePointer = null;
                stopTransmission();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 158,
                height: 158,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: buttonColor.withValues(
                    alpha: transmitting ? 0.85 : 0.13,
                  ),
                  border: Border.all(
                    color: buttonColor,
                    width: transmitting ? 4 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: buttonColor.withValues(
                        alpha: transmitting ? 0.35 : 0.12,
                      ),
                      blurRadius: transmitting ? 35 : 18,
                      spreadRadius: transmitting ? 3 : 0,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      receiving ? Icons.hearing_rounded : Icons.mic_rounded,
                      size: 49,
                      color: transmitting ? Colors.black : buttonColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      receiving
                          ? 'OCUPADO'
                          : transmitting
                          ? 'HABLANDO'
                          : 'PTT',
                      style: TextStyle(
                        fontSize: 15,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                        color: transmitting ? Colors.black : buttonColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            transmitting
                ? 'Suelta para dejar de hablar'
                : receiving
                ? 'Espera a que se libere el canal'
                : 'Mantén presionado para hablar',
            textAlign: TextAlign.center,
            style: const TextStyle(color: textSecondary, fontSize: 12),
          ),
          if (MediaQuery.sizeOf(context).width >= 760)
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Text(
                'También puedes usar la barra espaciadora',
                style: TextStyle(color: textSecondary, fontSize: 11),
              ),
            ),
          const SizedBox(height: 18),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: red),
            onPressed: endCall,
            icon: const Icon(Icons.call_end_rounded),
            label: const Text('Finalizar enlace'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------
  // SOLICITUD DE CONEXIÓN
  // ------------------------------------------------

  Widget pendingControls() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const CircularProgressIndicator(color: green),
          const SizedBox(height: 20),
          const Text(
            'Solicitud de enlace enviada',
            style: TextStyle(color: textSecondary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: connect,
              child: const Text('Simular aceptación de llamada'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: endCall,
            style: TextButton.styleFrom(foregroundColor: red),
            child: const Text('Cancelar solicitud'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------
  // HERRAMIENTAS TEMPORALES DE DEMOSTRACIÓN
  // ------------------------------------------------

  Widget demoControls() {
    if (!connected) return const SizedBox.shrink();

    return TalkieCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.science_outlined, color: textSecondary, size: 16),
              SizedBox(width: 7),
              Text(
                'MODO DE PRUEBAS',
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: state == RadioState.transmitting
                  ? null
                  : toggleRemoteTransmission,
              icon: const Icon(Icons.record_voice_over_rounded),
              label: Text(
                state == RadioState.receiving
                    ? 'Finalizar recepción simulada'
                    : 'Simular recepción',
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Simular interrupción al hablar',
              style: TextStyle(fontSize: 12),
            ),
            subtitle: const Text(
              'Genera un aviso después de 2 segundos',
              style: TextStyle(fontSize: 10),
            ),
            value: simulateInterruption,
            onChanged: state == RadioState.transmitting
                ? null
                : (value) {
                    setState(() {
                      simulateInterruption = value;
                    });
                  },
          ),
        ],
      ),
    );
  }
}
