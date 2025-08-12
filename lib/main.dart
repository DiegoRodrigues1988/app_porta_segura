import 'package:flutter/material.dart';

//-------------------------------------------------
// DADOS GLOBAIS DA APLICAÇÃO
// Em um app real, isso seria gerenciado por um banco de dados (Firebase, SQLite).
// Usar listas globais é uma forma simples de compartilhar dados entre telas.
//-------------------------------------------------
final List<Visitante> historicoVisitantes = [];
final List<Encomenda> encomendasPendentes = [];
final List<Encomenda> encomendasEntregues = [];
final List<Ocorrencia> historicoOcorrencias = [];


// O ponto de entrada principal para a aplicação Flutter.
void main() {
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
        primaryColor: const Color(0xFF0A2342), // Azul escuro
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0A2342), // Azul escuro
          secondary: Color(0xFFFFD700), // Dourado
          onPrimary: Colors.white,
          onSecondary: Colors.black,
          surface: Color(0xFF0A2342), // Cor dos Cards
          error: Colors.redAccent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey.shade600),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: const Color(0xFFFFD700), width: 2.0),
          ),
          labelStyle: TextStyle(color: Colors.grey.shade400),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Color(0xFFFFD700),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}

//-------------------------------------------------
// TELA DE LOGIN (Sem alterações)
//-------------------------------------------------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  void _performLogin() {
    if (_formKey.currentState!.validate()) {
      if (_usernameController.text == 'admin' && _passwordController.text == '1234') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usuário ou senha inválidos.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.security, size: 80, color: Theme.of(context).colorScheme.secondary),
                  const SizedBox(height: 20),
                  Text(
                    'Porta Segura',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Usuário',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, digite o nome de usuário';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, digite a senha';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      foregroundColor: Theme.of(context).colorScheme.onSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    onPressed: _performLogin,
                    child: const Text('Entrar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

//-------------------------------------------------
// TELA PRINCIPAL (HOME) (Sem alterações)
//-------------------------------------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 60, color: goldColor),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: goldColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMenuCard(
              context: context,
              icon: Icons.person_add_alt_1,
              title: 'Registro de Visitantes',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VisitantesPage()),
                );
              },
            ),
            _buildMenuCard(
              context: context,
              icon: Icons.inventory_2,
              title: 'Registro de Encomendas',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EncomendasPage()),
                );
              },
            ),
            _buildMenuCard(
              context: context,
              icon: Icons.report_problem,
              title: 'Registro de Ocorrências',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const OcorrenciasPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

//-------------------------------------------------
// MODELOS DE DADOS
//-------------------------------------------------
class Visitante {
  final String nome;
  final String documento;
  final String destino;
  final DateTime dataHoraEntrada;
  Visitante({required this.nome, required this.documento, required this.destino, required this.dataHoraEntrada});
}

// ATUALIZADO: Modelo de Encomenda
class Encomenda {
  final String apto;
  final String nomeMorador;
  final String remetente;
  final String? codigoRastreio;
  final DateTime dataHoraChegada;
  Encomenda({
    required this.apto,
    required this.nomeMorador,
    required this.remetente,
    this.codigoRastreio,
    required this.dataHoraChegada,
  });
}

class Ocorrencia {
  final String apto;
  final String titulo;
  final String descricao;
  final DateTime data;
  Ocorrencia({required this.apto, required this.titulo, required this.descricao, required this.data});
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
    barrierDismissible: false, // O usuário deve tocar em um botão
    builder: (BuildContext context) {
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
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Excluir'),
            onPressed: () {
              onConfirm();
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}


//-------------------------------------------------
// TELA DE REGISTRO DE VISITANTES (Sem alterações)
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

  void _registrarVisitante() {
    if (_formKey.currentState!.validate()) {
      final novoVisitante = Visitante(
        nome: _nomeController.text,
        documento: _documentoController.text,
        destino: _destinoController.text,
        dataHoraEntrada: DateTime.now(),
      );
      setState(() {
        historicoVisitantes.insert(0, novoVisitante);
      });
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
              ).then((_) => setState(() {}));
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
            const Text('Últimos 5 Registros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: historicoVisitantes.isEmpty
                  ? const Center(child: Text('Nenhum visitante registrado.'))
                  : ListView.builder(
                itemCount: historicoVisitantes.length > 5 ? 5 : historicoVisitantes.length,
                itemBuilder: (context, index) {
                  final visitante = historicoVisitantes[index];
                  String dataFormatada = "${visitante.dataHoraEntrada.day.toString().padLeft(2, '0')}/${visitante.dataHoraEntrada.month.toString().padLeft(2, '0')} ${visitante.dataHoraEntrada.hour.toString().padLeft(2, '0')}:${visitante.dataHoraEntrada.minute.toString().padLeft(2, '0')}";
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//-------------------------------------------------
// TELA DE REGISTRO DE ENCOMENDAS (ATUALIZADA)
//-------------------------------------------------
class EncomendasPage extends StatefulWidget {
  const EncomendasPage({super.key});
  @override
  State<EncomendasPage> createState() => _EncomendasPageState();
}

class _EncomendasPageState extends State<EncomendasPage> {
  final _formKey = GlobalKey<FormState>();
  // Controladores atualizados
  final _aptoController = TextEditingController();
  final _nomeMoradorController = TextEditingController();
  final _remetenteController = TextEditingController();
  final _codigoRastreioController = TextEditingController();

  void _registrarEncomenda() {
    if (_formKey.currentState!.validate()) {
      final nomeMorador = _nomeMoradorController.text;
      final apto = _aptoController.text;

      final novaEncomenda = Encomenda(
          apto: apto,
          nomeMorador: nomeMorador,
          remetente: _remetenteController.text,
          codigoRastreio: _codigoRastreioController.text,
          dataHoraChegada: DateTime.now()
      );

      setState(() {
        encomendasPendentes.insert(0, novaEncomenda);
      });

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

  void _marcarComoEntregue(int index) {
    final encomenda = encomendasPendentes[index];
    setState(() {
      encomendasPendentes.removeAt(index);
      encomendasEntregues.insert(0, encomenda);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.lightBlueAccent[100]),
            const SizedBox(width: 12),
            Expanded(child: Text('A encomenda de ${encomenda.remetente} foi retirada.')),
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
                  // Campos atualizados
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
              child: encomendasPendentes.isEmpty
                  ? const Center(child: Text('Nenhuma encomenda pendente.'))
                  : ListView.builder(
                itemCount: encomendasPendentes.length,
                itemBuilder: (context, index) {
                  final encomenda = encomendasPendentes[index];
                  return Card(
                    color: Theme.of(context).colorScheme.surface,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.inventory_2),
                      // Exibição atualizada
                      title: Text('Apto: ${encomenda.apto} - ${encomenda.nomeMorador}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('De: ${encomenda.remetente} | Cód: ${encomenda.codigoRastreio ?? "N/A"}'),
                      trailing: TextButton(
                        onPressed: () => _marcarComoEntregue(index),
                        child: Text('Entregue', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                      ),
                    ),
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
// TELA DE REGISTRO DE OCORRÊNCIAS (Sem alterações)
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

  void _registrarOcorrencia() {
    if (_formKey.currentState!.validate()) {
      final novaOcorrencia = Ocorrencia(
        apto: _aptoController.text,
        titulo: _tituloController.text,
        descricao: _descricaoController.text,
        data: DateTime.now(),
      );
      setState(() {
        historicoOcorrencias.insert(0, novaOcorrencia);
      });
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
              ).then((_) => setState(() {}));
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
            const Text('Últimas 5 Ocorrências', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: historicoOcorrencias.isEmpty
                  ? const Center(child: Text('Nenhuma ocorrência registrada.'))
                  : ListView.builder(
                itemCount: historicoOcorrencias.length > 5 ? 5 : historicoOcorrencias.length,
                itemBuilder: (context, index) {
                  final ocorrencia = historicoOcorrencias[index];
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//-------------------------------------------------
// TELAS DE HISTÓRICO
//-------------------------------------------------

// TELA DE HISTÓRICO DE VISITANTES (Sem alterações)
class HistoricoVisitantesPage extends StatefulWidget {
  const HistoricoVisitantesPage({super.key});

  @override
  State<HistoricoVisitantesPage> createState() => _HistoricoVisitantesPageState();
}

class _HistoricoVisitantesPageState extends State<HistoricoVisitantesPage> {
  void _excluirVisitante(int index) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Visitante',
      content: 'Tem certeza que deseja excluir o registro de "${historicoVisitantes[index].nome}"?',
      onConfirm: () {
        setState(() {
          historicoVisitantes.removeAt(index);
        });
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
      body: historicoVisitantes.isEmpty
          ? const Center(child: Text('O histórico de visitantes está vazio.'))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: historicoVisitantes.length,
        itemBuilder: (context, index) {
          final visitante = historicoVisitantes[index];
          String dataFormatada = "${visitante.dataHoraEntrada.day.toString().padLeft(2, '0')}/${visitante.dataHoraEntrada.month.toString().padLeft(2, '0')} ${visitante.dataHoraEntrada.hour.toString().padLeft(2, '0')}:${visitante.dataHoraEntrada.minute.toString().padLeft(2, '0')}";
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
                    onPressed: () => _excluirVisitante(index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// TELA DE HISTÓRICO DE ENCOMENDAS ENTREGUES (ATUALIZADA)
class HistoricoEncomendasPage extends StatefulWidget {
  const HistoricoEncomendasPage({super.key});

  @override
  State<HistoricoEncomendasPage> createState() => _HistoricoEncomendasPageState();
}

class _HistoricoEncomendasPageState extends State<HistoricoEncomendasPage> {
  void _excluirEncomenda(int index) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Encomenda',
      content: 'Tem certeza que deseja excluir o registro da encomenda de ${encomendasEntregues[index].remetente} para ${encomendasEntregues[index].nomeMorador}?',
      onConfirm: () {
        setState(() {
          encomendasEntregues.removeAt(index);
        });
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
      body: encomendasEntregues.isEmpty
          ? const Center(child: Text('Nenhuma encomenda foi marcada como entregue.'))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: encomendasEntregues.length,
        itemBuilder: (context, index) {
          final encomenda = encomendasEntregues[index];
          return Card(
            color: Theme.of(context).colorScheme.surface,
            child: ListTile(
              leading: const Icon(Icons.archive),
              title: Text('Apto: ${encomenda.apto} - ${encomenda.nomeMorador}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('De: ${encomenda.remetente} | Cód: ${encomenda.codigoRastreio ?? "N/A"}'),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                onPressed: () => _excluirEncomenda(index),
              ),
            ),
          );
        },
      ),
    );
  }
}

// TELA DE HISTÓRICO DE OCORRÊNCIAS (Sem alterações)
class HistoricoOcorrenciasPage extends StatefulWidget {
  const HistoricoOcorrenciasPage({super.key});

  @override
  State<HistoricoOcorrenciasPage> createState() => _HistoricoOcorrenciasPageState();
}

class _HistoricoOcorrenciasPageState extends State<HistoricoOcorrenciasPage> {
  void _excluirOcorrencia(int index) {
    _showDeleteConfirmationDialog(
      context: context,
      title: 'Excluir Ocorrência',
      content: 'Tem certeza que deseja excluir a ocorrência "${historicoOcorrencias[index].titulo}"?',
      onConfirm: () {
        setState(() {
          historicoOcorrencias.removeAt(index);
        });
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
      body: historicoOcorrencias.isEmpty
          ? const Center(child: Text('O histórico de ocorrências está vazio.'))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: historicoOcorrencias.length,
        itemBuilder: (context, index) {
          final ocorrencia = historicoOcorrencias[index];
          return Card(
            color: Theme.of(context).colorScheme.surface,
            child: ListTile(
              isThreeLine: true,
              leading: const Icon(Icons.report_problem),
              title: Text(ocorrencia.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Apto: ${ocorrencia.apto}\n${ocorrencia.descricao}'),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                onPressed: () => _excluirOcorrencia(index),
              ),
            ),
          );
        },
      ),
    );
  }
}
