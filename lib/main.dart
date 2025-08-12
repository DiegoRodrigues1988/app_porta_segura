import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// O ponto de entrada principal para a aplicação Flutter.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AppPortaSegura());
}

// O widget raiz da sua aplicação.
class AppPortaSegura extends StatelessWidget {
  const AppPortaSegura({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Porta Segura',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0A2342),
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0A2342),
          secondary: Color(0xFFFFD700),
          onPrimary: Colors.white,
          onSecondary: Colors.black,
          surface: Color(0xFF0A2342),
          error: Colors.redAccent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey.shade600),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2.0),
          ),
          labelStyle: TextStyle(color: Colors.grey.shade400),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Color(0xFFFFD700),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}

//-------------------------------------------------
// AUTH GATE - Decide qual tela mostrar
//-------------------------------------------------
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LoginRegisterPage();
        }
        return const HomePage();
      },
    );
  }
}


//-------------------------------------------------
// TELA DE LOGIN E REGISTRO
//-------------------------------------------------
class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key});

  @override
  State<LoginRegisterPage> createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> {
  bool _showLoginPage = true;

  void togglePages() {
    setState(() {
      _showLoginPage = !_showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showLoginPage) {
      return LoginPage(onTap: togglePages);
    } else {
      return RegisterPage(onTap: togglePages);
    }
  }
}


//-------------------------------------------------
// TELA DE LOGIN (Atualizada com Firebase Auth)
//-------------------------------------------------
class LoginPage extends StatefulWidget {
  final Function()? onTap;
  const LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordObscured = true;

  void _signIn() async {
    showDialog(
      context: context,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorMessage(e.message ?? "Ocorreu um erro");
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.security, size: 80, color: Theme.of(context).colorScheme.secondary),
                const SizedBox(height: 20),
                Text(
                  'Bem-vindo de volta!',
                  style: TextStyle(fontSize: 24, color: Colors.grey[300]),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _isPasswordObscured,
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordObscured ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordObscured = !_isPasswordObscured;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                  ),
                  onPressed: _signIn,
                  child: const Text('Entrar', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Não tem uma conta?"),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Registre-se agora",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//-------------------------------------------------
// TELA DE REGISTRO
//-------------------------------------------------
class RegisterPage extends StatefulWidget {
  final Function()? onTap;
  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  void _signUp() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorMessage("As senhas não coincidem!");
      return;
    }

    showDialog(
      context: context,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorMessage(e.message ?? "Ocorreu um erro");
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.person_add, size: 80, color: Theme.of(context).colorScheme.secondary),
                const SizedBox(height: 20),
                Text(
                  'Crie sua conta',
                  style: TextStyle(fontSize: 24, color: Colors.grey[300]),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _isPasswordObscured,
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordObscured ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordObscured = !_isPasswordObscured;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _isConfirmPasswordObscured,
                  decoration: InputDecoration(
                    labelText: 'Confirmar Senha',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordObscured ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordObscured = !_isConfirmPasswordObscured;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                  ),
                  onPressed: _signUp,
                  child: const Text('Registrar', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Já tem uma conta?"),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Faça o login",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}


//-------------------------------------------------
// TELA PRINCIPAL (HOME) - Atualizada com 5 menus
//-------------------------------------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _signOut() {
    FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          'Menu Principal',
          style: TextStyle(
            color: Theme.of(context).colorScheme.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            tooltip: "Sair",
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMenuRow(context, [
              _buildMenuItem(context, Icons.person_add_alt_1, 'Registro de Visitantes', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const VisitantesPage()))),
              _buildMenuItem(context, Icons.inventory_2, 'Registro de Encomendas', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EncomendasPage()))),
            ]),
            _buildMenuRow(context, [
              _buildMenuItem(context, Icons.report_problem, 'Registro de Ocorrências', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const OcorrenciasPage()))),
              _buildMenuItem(context, Icons.directions_car, 'Registro de Veículos', () => Navigator.push(context, MaterialPageRoute(builder: (context) => const VeiculosPage()))),
            ]),
            _buildMenuCard(
              context: context,
              icon: Icons.emergency,
              title: 'Telefones de Emergência',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TelefonesEmergenciaPage())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuRow(BuildContext context, List<Widget> children) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: children,
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _buildMenuCard(context: context, icon: icon, title: title, onTap: onTap),
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final Color goldColor = Theme.of(context).colorScheme.secondary;
    final Color darkBlueColor = Theme.of(context).colorScheme.primary;

    return Card(
      elevation: 8.0,
      color: darkBlueColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: goldColor, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: goldColor),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: goldColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


//-------------------------------------------------
// MODELOS DE DADOS
//-------------------------------------------------
class Visitante {
  final String id;
  final String nome;
  final String documento;
  final String destino;
  final Timestamp dataHoraEntrada;

  Visitante({required this.id, required this.nome, required this.documento, required this.destino, required this.dataHoraEntrada});

  factory Visitante.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Visitante(
      id: doc.id,
      nome: data['nome'] ?? '',
      documento: data['documento'] ?? '',
      destino: data['destino'] ?? '',
      dataHoraEntrada: data['dataHoraEntrada'] ?? Timestamp.now(),
    );
  }
}

class Encomenda {
  final String id;
  final String apto;
  final String nomeMorador;
  final String remetente;
  final String? codigoRastreio;
  final Timestamp dataHoraChegada;
  final String status;

  Encomenda({
    required this.id,
    required this.apto,
    required this.nomeMorador,
    required this.remetente,
    this.codigoRastreio,
    required this.dataHoraChegada,
    required this.status,
  });

  factory Encomenda.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Encomenda(
      id: doc.id,
      apto: data['apto'] ?? '',
      nomeMorador: data['nomeMorador'] ?? '',
      remetente: data['remetente'] ?? '',
      codigoRastreio: data['codigoRastreio'],
      dataHoraChegada: data['dataHoraChegada'] ?? Timestamp.now(),
      status: data['status'] ?? 'pendente',
    );
  }
}

class Ocorrencia {
  final String id;
  final String apto;
  final String titulo;
  final String descricao;
  final Timestamp data;

  Ocorrencia({required this.id, required this.apto, required this.titulo, required this.descricao, required this.data});

  factory Ocorrencia.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Ocorrencia(
      id: doc.id,
      apto: data['apto'] ?? '',
      titulo: data['titulo'] ?? '',
      descricao: data['descricao'] ?? '',
      data: data['data'] ?? Timestamp.now(),
    );
  }
}

class Veiculo {
  final String id;
  final String placa;
  final String modelo;
  final String destino;
  final Timestamp dataHoraEntrada;
  final Timestamp? dataHoraSaida;

  Veiculo({
    required this.id,
    required this.placa,
    required this.modelo,
    required this.destino,
    required this.dataHoraEntrada,
    this.dataHoraSaida,
  });

  factory Veiculo.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Veiculo(
      id: doc.id,
      placa: data['placa'] ?? '',
      modelo: data['modelo'] ?? '',
      destino: data['destino'] ?? '',
      dataHoraEntrada: data['dataHoraEntrada'] ?? Timestamp.now(),
      dataHoraSaida: data['dataHoraSaida'],
    );
  }
}

class ContatoEmergencia {
  final String id;
  final String nome;
  final String telefone;

  ContatoEmergencia({required this.id, required this.nome, required this.telefone});

  factory ContatoEmergencia.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ContatoEmergencia(
      id: doc.id,
      nome: data['nome'] ?? '',
      telefone: data['telefone'] ?? '',
    );
  }
}

//-------------------------------------------------
// FUNÇÃO AUXILIAR PARA DIÁLOGO DE EXCLUSÃO
//-------------------------------------------------
Future<void> _showDeleteConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  required VoidCallback onConfirm,
}) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: const Color(0xFF0A2342),
        title: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text(content),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Excluir'),
            onPressed: () {
              onConfirm();
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      );
    },
  );
}


// As outras telas (Visitantes, Encomendas, Ocorrências, Veículos e seus Históricos) continuam aqui...
// ... (código das outras telas)

//-------------------------------------------------
// TELA DE REGISTRO DE VISITANTES
//-------------------------------------------------
class VisitantesPage extends StatefulWidget {
  const VisitantesPage({super.key});
  @override
  State<VisitantesPage> createState() => _VisitantesPageState();
}

class _VisitantesPageState extends State<VisitantesPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _documentoController = TextEditingController();
  final _destinoController = TextEditingController();

  final CollectionReference visitantesCollection = FirebaseFirestore.instance.collection('visitantes');

  void _registrarVisitante() async {
    if (_formKey.currentState!.validate()) {
      await visitantesCollection.add({
        'nome': _nomeController.text,
        'documento': _documentoController.text,
        'destino': _destinoController.text,
        'dataHoraEntrada': Timestamp.now(),
      });

      if (!mounted) return;

      _nomeController.clear();
      _documentoController.clear();
      _destinoController.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visitante registrado!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro de Visitantes', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Histórico de Visitantes',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoricoVisitantesPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome do Visitante'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _documentoController, decoration: const InputDecoration(labelText: 'Documento (RG/CPF)'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _destinoController, decoration: const InputDecoration(labelText: 'Destino (Apto/Bloco)'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _registrarVisitante,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Theme.of(context).colorScheme.secondary, foregroundColor: Theme.of(context).colorScheme.onSecondary),
                    child: const Text('Registrar Entrada', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const Divider(height: 40, color: Colors.grey),
            const Text('Últimos Registros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: visitantesCollection.orderBy('dataHoraEntrada', descending: true).limit(5).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Erro: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('Nenhum visitante registrado.'));
                    }

                    final visitantesDocs = snapshot.data!.docs;
                    return ListView.builder(
                      itemCount: visitantesDocs.length,
                      itemBuilder: (context, index) {
                        final visitante = Visitante.fromFirestore(visitantesDocs[index]);
                        DateTime data = visitante.dataHoraEntrada.toDate();
                        String dataFormatada = "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')} ${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}";
                        return Card(
                          color: Theme.of(context).colorScheme.surface,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.person),
                            title: Text(visitante.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Destino: ${visitante.destino}'),
                            trailing: Text(dataFormatada),
                          ),
                        );
                      },
                    );
                  },
                )
            ),
          ],
        ),
      ),
    );
  }
}

//-------------------------------------------------
// TELA DE REGISTRO DE ENCOMENDAS
//-------------------------------------------------
class EncomendasPage extends StatefulWidget {
  const EncomendasPage({super.key});
  @override
  State<EncomendasPage> createState() => _EncomendasPageState();
}

class _EncomendasPageState extends State<EncomendasPage> {
  final _formKey = GlobalKey<FormState>();
  final _aptoController = TextEditingController();
  final _nomeMoradorController = TextEditingController();
  final _remetenteController = TextEditingController();
  final _codigoRastreioController = TextEditingController();

  final CollectionReference encomendasCollection = FirebaseFirestore.instance.collection('encomendas');

  void _registrarEncomenda() async {
    if (_formKey.currentState!.validate()) {
      final nomeMorador = _nomeMoradorController.text;
      final apto = _aptoController.text;

      await encomendasCollection.add({
        'apto': apto,
        'nomeMorador': nomeMorador,
        'remetente': _remetenteController.text,
        'codigoRastreio': _codigoRastreioController.text,
        'dataHoraChegada': Timestamp.now(),
        'status': 'pendente',
      });

      if (!mounted) return;

      _aptoController.clear();
      _nomeMoradorController.clear();
      _remetenteController.clear();
      _codigoRastreioController.clear();
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.message, color: Colors.greenAccent[400]),
              const SizedBox(width: 12),
              Expanded(child: Text('Notificação enviada para $nomeMorador (Apto $apto): "Sua encomenda chegou!"')),
            ],
          ),
          backgroundColor: const Color(0xFF128C7E),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _marcarComoEntregue(String docId, String remetente) async {
    await encomendasCollection.doc(docId).update({'status': 'entregue'});

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.lightBlueAccent[100]),
            const SizedBox(width: 12),
            Expanded(child: Text('A encomenda de $remetente foi retirada.')),
          ],
        ),
        backgroundColor: Colors.blueGrey[800],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro de Encomendas', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive),
            tooltip: 'Encomendas Entregues',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoricoEncomendasPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(controller: _aptoController, decoration: const InputDecoration(labelText: 'Destino (Apto/Bloco)'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _nomeMoradorController, decoration: const InputDecoration(labelText: 'Nome do Morador'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _remetenteController, decoration: const InputDecoration(labelText: 'Remetente'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _codigoRastreioController, decoration: const InputDecoration(labelText: 'Código de Rastreio (Opcional)')),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _registrarEncomenda,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Theme.of(context).colorScheme.secondary, foregroundColor: Theme.of(context).colorScheme.onSecondary),
                    child: const Text('Registrar Encomenda', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const Divider(height: 40, color: Colors.grey),
            const Text('Encomendas Pendentes de Retirada', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: encomendasCollection.where('status', isEqualTo: 'pendente').orderBy('dataHoraChegada', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('Nenhuma encomenda pendente.'));
                  }
                  final encomendasDocs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: encomendasDocs.length,
                    itemBuilder: (context, index) {
                      final encomenda = Encomenda.fromFirestore(encomendasDocs[index]);
                      return Card(
                        color: Theme.of(context).colorScheme.surface,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: const Icon(Icons.inventory_2),
                          title: Text('Apto: ${encomenda.apto} - ${encomenda.nomeMorador}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('De: ${encomenda.remetente} | Cód: ${encomenda.codigoRastreio ?? "N/A"}'),
                          trailing: TextButton(
                            onPressed: () => _marcarComoEntregue(encomenda.id, encomenda.remetente),
                            child: Text('Entregue', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//-------------------------------------------------
// TELA DE REGISTRO DE OCORRÊNCIAS
//-------------------------------------------------
class OcorrenciasPage extends StatefulWidget {
  const OcorrenciasPage({super.key});
  @override
  State<OcorrenciasPage> createState() => _OcorrenciasPageState();
}

class _OcorrenciasPageState extends State<OcorrenciasPage> {
  final _formKey = GlobalKey<FormState>();
  final _aptoController = TextEditingController();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();

  final CollectionReference ocorrenciasCollection = FirebaseFirestore.instance.collection('ocorrencias');

  void _registrarOcorrencia() async {
    if (_formKey.currentState!.validate()) {
      await ocorrenciasCollection.add({
        'apto': _aptoController.text,
        'titulo': _tituloController.text,
        'descricao': _descricaoController.text,
        'data': Timestamp.now(),
      });

      if (!mounted) return;

      _aptoController.clear();
      _tituloController.clear();
      _descricaoController.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocorrência registrada!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro de Ocorrências', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_copy),
            tooltip: 'Histórico de Ocorrências',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoricoOcorrenciasPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(controller: _aptoController, decoration: const InputDecoration(labelText: 'Apto / Bloco'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _tituloController, decoration: const InputDecoration(labelText: 'Título da Ocorrência'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _descricaoController, decoration: const InputDecoration(labelText: 'Descrição Detalhada'), maxLines: 3, validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _registrarOcorrencia,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Theme.of(context).colorScheme.secondary, foregroundColor: Theme.of(context).colorScheme.onSecondary),
                    child: const Text('Registrar Ocorrência', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const Divider(height: 40, color: Colors.grey),
            const Text('Últimas Ocorrências', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: ocorrenciasCollection.orderBy('data', descending: true).limit(5).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('Nenhuma ocorrência registrada.'));
                    }
                    final ocorrenciasDocs = snapshot.data!.docs;
                    return ListView.builder(
                      itemCount: ocorrenciasDocs.length,
                      itemBuilder: (context, index) {
                        final ocorrencia = Ocorrencia.fromFirestore(ocorrenciasDocs[index]);
                        return Card(
                          color: Theme.of(context).colorScheme.surface,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.report_problem),
                            title: Text(ocorrencia.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Apto: ${ocorrencia.apto}'),
                          ),
                        );
                      },
                    );
                  },
                )
            ),
          ],
        ),
      ),
    );
  }
}

//-------------------------------------------------
// TELA DE REGISTRO DE VEÍCULOS
//-------------------------------------------------
class VeiculosPage extends StatefulWidget {
  const VeiculosPage({super.key});
  @override
  State<VeiculosPage> createState() => _VeiculosPageState();
}

class _VeiculosPageState extends State<VeiculosPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _destinoController = TextEditingController();

  final CollectionReference veiculosCollection = FirebaseFirestore.instance.collection('veiculos');

  void _registrarEntrada() async {
    if (_formKey.currentState!.validate()) {
      await veiculosCollection.add({
        'placa': _placaController.text.toUpperCase(),
        'modelo': _modeloController.text,
        'destino': _destinoController.text,
        'dataHoraEntrada': Timestamp.now(),
        'dataHoraSaida': null, // Nulo indica que está dentro
      });

      if (!mounted) return;

      _placaController.clear();
      _modeloController.clear();
      _destinoController.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrada de veículo registrada!'), backgroundColor: Colors.green),
      );
    }
  }

  void _registrarSaida(String docId) async {
    await veiculosCollection.doc(docId).update({'dataHoraSaida': Timestamp.now()});

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saída de veículo registrada!'), backgroundColor: Colors.blueAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro de Veículos', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Histórico de Veículos',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoricoVeiculosPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(controller: _placaController, decoration: const InputDecoration(labelText: 'Placa'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _modeloController, decoration: const InputDecoration(labelText: 'Modelo'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _destinoController, decoration: const InputDecoration(labelText: 'Destino (Apto/Bloco)'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _registrarEntrada,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Theme.of(context).colorScheme.secondary, foregroundColor: Theme.of(context).colorScheme.onSecondary),
                    child: const Text('Registrar Entrada', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const Divider(height: 40, color: Colors.grey),
            const Text('Veículos Atualmente Dentro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: veiculosCollection.where('dataHoraSaida', isEqualTo: null).orderBy('dataHoraEntrada', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('Nenhum veículo no local.'));
                  }
                  final veiculosDocs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: veiculosDocs.length,
                    itemBuilder: (context, index) {
                      final veiculo = Veiculo.fromFirestore(veiculosDocs[index]);
                      return Card(
                        color: Theme.of(context).colorScheme.surface,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: const Icon(Icons.directions_car),
                          title: Text('${veiculo.placa} - ${veiculo.modelo}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Destino: ${veiculo.destino}'),
                          trailing: TextButton(
                            onPressed: () => _registrarSaida(veiculo.id),
                            child: Text('Registrar Saída', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// As outras telas de Histórico continuam aqui...
// ... (código das outras telas de histórico)

//-------------------------------------------------
// TELAS DE HISTÓRICO
//-------------------------------------------------

class HistoricoVisitantesPage extends StatelessWidget {
  const HistoricoVisitantesPage({super.key});

  void _excluirVisitante(BuildContext context, String docId, String nome) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Visitante',
      content: 'Tem certeza que deseja excluir o registro de "$nome"?',
      onConfirm: () async {
        await FirebaseFirestore.instance.collection('visitantes').doc(docId).delete();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Histórico de Visitantes', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('visitantes').orderBy('dataHoraEntrada', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('O histórico de visitantes está vazio.'));
            }
            final visitantesDocs = snapshot.data!.docs;
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: visitantesDocs.length,
              itemBuilder: (context, index) {
                final visitante = Visitante.fromFirestore(visitantesDocs[index]);
                DateTime data = visitante.dataHoraEntrada.toDate();
                String dataFormatada = "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')} ${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}";
                return Card(
                  color: Theme.of(context).colorScheme.surface,
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(visitante.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Destino: ${visitante.destino} - Doc: ${visitante.documento}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(dataFormatada),
                        IconButton(
                          icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                          onPressed: () => _excluirVisitante(context, visitante.id, visitante.nome),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        )
    );
  }
}

class HistoricoEncomendasPage extends StatelessWidget {
  const HistoricoEncomendasPage({super.key});

  void _excluirEncomenda(BuildContext context, String docId, String nomeMorador) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Encomenda',
      content: 'Tem certeza que deseja excluir o registro da encomenda para $nomeMorador?',
      onConfirm: () async {
        await FirebaseFirestore.instance.collection('encomendas').doc(docId).delete();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Encomendas Entregues', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('encomendas').where('status', isEqualTo: 'entregue').orderBy('dataHoraChegada', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Nenhuma encomenda foi marcada como entregue.'));
          }
          final encomendasDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: encomendasDocs.length,
            itemBuilder: (context, index) {
              final encomenda = Encomenda.fromFirestore(encomendasDocs[index]);
              return Card(
                color: Theme.of(context).colorScheme.surface,
                child: ListTile(
                  leading: const Icon(Icons.archive),
                  title: Text('Apto: ${encomenda.apto} - ${encomenda.nomeMorador}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('De: ${encomenda.remetente} | Cód: ${encomenda.codigoRastreio ?? "N/A"}'),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                    onPressed: () => _excluirEncomenda(context, encomenda.id, encomenda.nomeMorador),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class HistoricoOcorrenciasPage extends StatelessWidget {
  const HistoricoOcorrenciasPage({super.key});

  void _excluirOcorrencia(BuildContext context, String docId, String titulo) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Ocorrência',
      content: 'Tem certeza que deseja excluir a ocorrência "$titulo"?',
      onConfirm: () async {
        await FirebaseFirestore.instance.collection('ocorrencias').doc(docId).delete();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Histórico de Ocorrências', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('ocorrencias').orderBy('data', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('O histórico de ocorrências está vazio.'));
          }
          final ocorrenciasDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: ocorrenciasDocs.length,
            itemBuilder: (context, index) {
              final ocorrencia = Ocorrencia.fromFirestore(ocorrenciasDocs[index]);
              return Card(
                color: Theme.of(context).colorScheme.surface,
                child: ListTile(
                  isThreeLine: true,
                  leading: const Icon(Icons.report_problem),
                  title: Text(ocorrencia.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Apto: ${ocorrencia.apto}\n${ocorrencia.descricao}'),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                    onPressed: () => _excluirOcorrencia(context, ocorrencia.id, ocorrencia.titulo),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class HistoricoVeiculosPage extends StatelessWidget {
  const HistoricoVeiculosPage({super.key});

  void _excluirVeiculo(BuildContext context, String docId, String placa) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Registro',
      content: 'Tem certeza que deseja excluir o registro do veículo de placa "$placa"?',
      onConfirm: () async {
        await FirebaseFirestore.instance.collection('veiculos').doc(docId).delete();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Histórico de Veículos', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('veiculos').orderBy('dataHoraEntrada', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('O histórico de veículos está vazio.'));
            }
            final veiculosDocs = snapshot.data!.docs;
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: veiculosDocs.length,
              itemBuilder: (context, index) {
                final veiculo = Veiculo.fromFirestore(veiculosDocs[index]);
                DateTime dataEntrada = veiculo.dataHoraEntrada.toDate();
                String entradaFormatada = "${dataEntrada.day.toString().padLeft(2, '0')}/${dataEntrada.month.toString().padLeft(2, '0')} ${dataEntrada.hour.toString().padLeft(2, '0')}:${dataEntrada.minute.toString().padLeft(2, '0')}";

                String saidaFormatada = "Ainda no local";
                if(veiculo.dataHoraSaida != null) {
                  DateTime dataSaida = veiculo.dataHoraSaida!.toDate();
                  saidaFormatada = "${dataSaida.day.toString().padLeft(2, '0')}/${dataSaida.month.toString().padLeft(2, '0')} ${dataSaida.hour.toString().padLeft(2, '0')}:${dataSaida.minute.toString().padLeft(2, '0')}";
                }

                return Card(
                  color: Theme.of(context).colorScheme.surface,
                  child: ListTile(
                    leading: const Icon(Icons.directions_car),
                    title: Text('${veiculo.placa} - ${veiculo.modelo}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Entrada: $entradaFormatada\nSaída: $saidaFormatada'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                      onPressed: () => _excluirVeiculo(context, veiculo.id, veiculo.placa),
                    ),
                  ),
                );
              },
            );
          },
        )
    );
  }
}

//-------------------------------------------------
// NOVA TELA DE TELEFONES DE EMERGÊNCIA
//-------------------------------------------------
class TelefonesEmergenciaPage extends StatefulWidget {
  const TelefonesEmergenciaPage({super.key});

  @override
  State<TelefonesEmergenciaPage> createState() => _TelefonesEmergenciaPageState();
}

class _TelefonesEmergenciaPageState extends State<TelefonesEmergenciaPage> {
  final CollectionReference emergenciaCollection = FirebaseFirestore.instance.collection('telefonesEmergencia');

  @override
  void initState() {
    super.initState();
    _preencherTelefonesIniciais();
  }

  void _preencherTelefonesIniciais() async {
    final snapshot = await emergenciaCollection.limit(1).get();
    if (snapshot.docs.isEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      final telefones = {
        'Polícia Militar': '190',
        'SAMU (Ambulância)': '192',
        'Corpo de Bombeiros': '193',
        'Defesa Civil': '199',
        'Disque Denúncia': '181',
        'Polícia Civil': '197',
        'Guarda Municipal': '153',
        'Companhia de Energia': '0800...',
        'Companhia de Água/Esgoto': '0800...',
      };
      telefones.forEach((nome, telefone) {
        final docRef = emergenciaCollection.doc();
        batch.set(docRef, {'nome': nome, 'telefone': telefone});
      });
      await batch.commit();
    }
  }

  void _adicionarOuEditarContato([DocumentSnapshot? doc]) {
    final nomeController = TextEditingController(text: doc != null ? doc['nome'] : '');
    final telefoneController = TextEditingController(text: doc != null ? doc['telefone'] : '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0A2342),
          title: Text(doc == null ? 'Adicionar Contato' : 'Editar Contato', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nomeController, decoration: const InputDecoration(labelText: 'Nome do Serviço'), validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
                TextFormField(controller: telefoneController, decoration: const InputDecoration(labelText: 'Telefone'), keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            TextButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final data = {
                    'nome': nomeController.text,
                    'telefone': telefoneController.text,
                  };
                  if (doc == null) {
                    await emergenciaCollection.add(data);
                  } else {
                    await emergenciaCollection.doc(doc.id).update(data);
                  }
                  if (mounted) Navigator.pop(context);
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _excluirContato(String docId, String nome) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Contato',
      content: 'Tem certeza que deseja excluir o contato "$nome"?',
      onConfirm: () async {
        await emergenciaCollection.doc(docId).delete();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Telefones de Emergência', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: emergenciaCollection.orderBy('nome').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Nenhum contato de emergência cadastrado.'));
          }
          final contatosDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: contatosDocs.length,
            itemBuilder: (context, index) {
              final contatoDoc = contatosDocs[index];
              final contato = ContatoEmergencia.fromFirestore(contatoDoc);
              return Card(
                color: Theme.of(context).colorScheme.surface,
                child: ListTile(
                  leading: const Icon(Icons.phone_in_talk),
                  title: Text(contato.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(contato.telefone, style: const TextStyle(fontSize: 16)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.secondary),
                        onPressed: () => _adicionarOuEditarContato(contatoDoc),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                        onPressed: () => _excluirContato(contato.id, contato.nome),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _adicionarOuEditarContato(),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onSecondary),
      ),
    );
  }
}
