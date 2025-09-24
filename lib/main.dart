import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ---------------------------
// Modelos de Dados e Provider
// ---------------------------

// Classe para representar um destino
class DestinoInfo {
  final String nome;
  final String imagemUrl;
  final int valorDiaria;
  final int valorPessoa;

  const DestinoInfo({
    required this.nome,
    required this.imagemUrl,
    required this.valorDiaria,
    required this.valorPessoa,
  });
}

// Classe Provider para gerenciar o estado do "carrinho de compras"
class CarrinhoProvider extends ChangeNotifier {
  DestinoInfo? destinoSelecionado;
  int _nDiarias = 0;
  int _nPessoas = 0;
  double _total = 0.0;
  String _formaPagamento = '';

  int get nDiarias => _nDiarias;
  int get nPessoas => _nPessoas;
  double get total => _total;
  String get formaPagamento => _formaPagamento;

  void calcularTotal(DestinoInfo destino, int diarias, int pessoas, String pagamento) {
    destinoSelecionado = destino;
    _nDiarias = diarias;
    _nPessoas = pessoas;
    _formaPagamento = pagamento;

    double valorBase = (diarias * destino.valorDiaria) + (pessoas * destino.valorPessoa).toDouble();

    if (pagamento == 'PIX') {
      _total = valorBase * 0.90; // Aplica 10% de desconto
    } else {
      _total = valorBase;
    }
    
    notifyListeners();
  }

  void limpar() {
    destinoSelecionado = null;
    _nDiarias = 0;
    _nPessoas = 0;
    _total = 0.0;
    _formaPagamento = '';
    notifyListeners();
  }
}

// ---------------------------
// Ponto de Entrada da Aplicação
// ---------------------------

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CarrinhoProvider(),
      child: const SMHotelApp(),
    ),
  );
}

class SMHotelApp extends StatelessWidget {
  const SMHotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'S&M Hotel',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: const Color(0xFFF0F2F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A237E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3F51B5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const TelaLogin(),
        '/cadastro': (context) => const TelaCadastro(),
        '/home': (context) => const Home(),
        '/checkout': (context) => const TelaCheckout(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

// ---------------------------
// Tela de Login
// ---------------------------

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);

    // --- CORREÇÃO IMPORTANTE ---
    // Use 'localhost' se estiver rodando como uma aplicação web (Chrome).
    // Use '10.0.2.2' para o emulador Android.
    // Use o IP da sua máquina na rede (ex: '192.168.1.10') para um dispositivo físico.
    const String apiUrl = 'http://localhost:3000/usuario';
    
    print('Tentando conectar a: $apiUrl');
    
    try {
      final response = await http.get(Uri.parse(apiUrl));
      
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> usuarios = json.decode(response.body);
        var usuario = usuarios.firstWhere(
          (user) => user['email'] == _emailController.text && user['senha'] == _senhaController.text,
          orElse: () => null,
        );

        if (usuario != null && mounted) {
          print('Login bem-sucedido!');
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          _showErrorDialog('Email ou senha inválidos.');
        }
      } else {
        _showErrorDialog('Erro ao conectar ao servidor. Código: ${response.statusCode}');
      }
    } catch (e) {
      print('Erro na chamada de login: $e');
      _showErrorDialog('Não foi possível conectar. Verifique o IP do servidor e a conexão.');
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorDialog(String message) {
     if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.hotel, size: 80, color: Color(0xFF1A237E)),
              const SizedBox(height: 16),
              const Text(
                'Bem-vindo ao S&M Hotel',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _senhaController,
                decoration: const InputDecoration(labelText: 'Senha', border: OutlineInputBorder()),
                obscureText: true,
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _login,
                      child: const Text('Entrar'),
                    ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/cadastro'),
                child: const Text('Não tem uma conta? Cadastre-se'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------
// Tela de Cadastro
// ---------------------------

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
    final _emailController = TextEditingController();
    final _senhaController = TextEditingController();
    final _nomeController = TextEditingController();
    bool _isLoading = false;

    Future<void> _cadastrar() async {
        setState(() => _isLoading = true);
        
        // Adapte o IP aqui também se necessário
        const String apiUrl = 'http://localhost:3000/cadastro-usuario';

        try {
            final response = await http.post(
                Uri.parse(apiUrl),
                headers: {'Content-Type': 'application/json'},
                body: json.encode({
                    'nome': _nomeController.text,
                    'email': _emailController.text,
                    'senha': _senhaController.text,
                }),
            );

            if (response.statusCode == 201 && mounted) { // 201 Created
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cadastro realizado com sucesso!'), backgroundColor: Colors.green),
                );
                Navigator.pop(context);
            } else {
                 _showErrorDialog('Erro ao realizar cadastro.');
            }
        } catch (e) {
            _showErrorDialog('Erro de conexão. Verifique o servidor.');
        } finally {
            if(mounted) setState(() => _isLoading = false);
        }
    }

    void _showErrorDialog(String message) {
       if (!mounted) return;
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('Cadastro de Usuário')),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                    children: [
                        TextField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder())),
                        const SizedBox(height: 16),
                        TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 16),
                        TextField(controller: _senhaController, decoration: const InputDecoration(labelText: 'Senha', border: OutlineInputBorder()), obscureText: true),
                        const SizedBox(height: 24),
                        _isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton(onPressed: _cadastrar, child: const Text('Cadastrar')),
                    ],
                ),
            ),
        );
    }
}


// ---------------------------
// Tela Home
// ---------------------------

class Home extends StatelessWidget {
  const Home({super.key});

  // Lista de destinos com imagens locais
  final List<DestinoInfo> destinos = const [
      DestinoInfo(nome: 'Angra dos Reis', imagemUrl: 'assets/images/angra_dos_reis.jpg', valorDiaria: 384, valorPessoa: 70),
      DestinoInfo(nome: 'Jericoacoara', imagemUrl: 'assets/images/jericoacoara.jpg', valorDiaria: 571, valorPessoa: 75),
      DestinoInfo(nome: 'Arraial do Cabo', imagemUrl: 'assets/images/arraial_do_cabo.jpg', valorDiaria: 534, valorPessoa: 65),
      DestinoInfo(nome: 'Florianópolis', imagemUrl: 'assets/images/florianopolis.jpg', valorDiaria: 348, valorPessoa: 85),
      DestinoInfo(nome: 'Madri', imagemUrl: 'assets/images/madri.jpg', valorDiaria: 401, valorPessoa: 85),
      DestinoInfo(nome: 'Paris', imagemUrl: 'assets/images/paris.jpg', valorDiaria: 546, valorPessoa: 95),
      DestinoInfo(nome: 'Orlando', imagemUrl: 'assets/images/orlando.jpg', valorDiaria: 616, valorPessoa: 105),
      DestinoInfo(nome: 'Las Vegas', imagemUrl: 'assets/images/las_vegas.jpg', valorDiaria: 504, valorPessoa: 110),
      DestinoInfo(nome: 'Roma', imagemUrl: 'assets/images/roma.jpg', valorDiaria: 478, valorPessoa: 85),
      DestinoInfo(nome: 'Chile', imagemUrl: 'assets/images/chile.jpg', valorDiaria: 446, valorPessoa: 95),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('S&M Hotel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_checkout),
            onPressed: () => Navigator.pushNamed(context, '/checkout'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: destinos.length,
        itemBuilder: (context, index) {
          return DestinoWidget(destino: destinos[index]);
        },
      ),
    );
  }
}

// ---------------------------
// Widget de Destino (Item da Lista)
// ---------------------------

class DestinoWidget extends StatefulWidget {
  final DestinoInfo destino;

  const DestinoWidget({super.key, required this.destino});

  @override
  State<DestinoWidget> createState() => _DestinoWidgetState();
}

class _DestinoWidgetState extends State<DestinoWidget> {
  int _nDiarias = 0;
  int _nPessoas = 0;

  // a) Função para incrementar dias
  void _dias() {
    setState(() {
      _nDiarias++;
    });
  }

  // b) Função para incrementar pessoas
  void _n_pessoas() {
    setState(() {
      _nPessoas++;
    });
  }

  // d) Função para limpar os campos
  void _limpar() {
    setState(() {
      _nDiarias = 0;
      _nPessoas = 0;
    });
  }

  // c) Função para calcular o total
  void _calctotal(BuildContext context) {
    if (_nDiarias == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, adicione pelo menos uma diária.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Forma de Pagamento'),
          content: const Text('Escolha a forma de pagamento.'),
          actions: <Widget>[
            TextButton(
              child: const Text('PIX (10% OFF)'),
              onPressed: () {
                final carrinho = Provider.of<CarrinhoProvider>(context, listen: false);
                carrinho.calcularTotal(widget.destino, _nDiarias, _nPessoas, 'PIX');
                Navigator.of(context).pop(); // Fecha o dialog
                Navigator.pushNamed(context, '/checkout');
              },
            ),
            TextButton(
              child: const Text('Outro'),
              onPressed: () {
                 final carrinho = Provider.of<CarrinhoProvider>(context, listen: false);
                 carrinho.calcularTotal(widget.destino, _nDiarias, _nPessoas, 'Outro');
                 Navigator.of(context).pop(); // Fecha o dialog
                 Navigator.pushNamed(context, '/checkout');
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        // Tamanho aproximado para manter proporção, mas flexível
        // height: 393, 
        // width: 250, // Usar a largura da tela é melhor para responsividade
        child: Column(
          children: [
            Stack(
              children: [
                Image.asset( // Alterado de Image.network para Image.asset
                  widget.destino.imagemUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => 
                    Container(height: 200, color: Colors.grey[300], child: const Center(child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error),
                        SizedBox(height: 8),
                        Text('Imagem não encontrada'),
                      ],
                    ))),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.destino.nome,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Diária: R\$ ${widget.destino.valorDiaria},00',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'Por pessoa: R\$ ${widget.destino.valorPessoa},00',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildCounter('Diárias', _nDiarias, _dias),
                      _buildCounter('Acomp.', _nPessoas, _n_pessoas),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _calctotal(context),
                          icon: const Icon(Icons.calculate),
                          label: const Text('Calcular'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        ),
                      ),
                      const SizedBox(width: 10),
                       IconButton(
                        onPressed: _limpar,
                        icon: const Icon(Icons.delete_sweep),
                        tooltip: 'Limpar Campos',
                        style: IconButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounter(String label, int value, VoidCallback onPressed) {
    return Row(
      children: [
        Text('$label:', style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(
          '$value',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onPressed,
          icon: const Icon(Icons.add_circle),
          color: Theme.of(context).primaryColor,
        )
      ],
    );
  }
}

// ---------------------------
// Tela de Checkout
// ---------------------------
class TelaCheckout extends StatelessWidget {
  const TelaCheckout({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Consumer<CarrinhoProvider>(
        builder: (context, carrinho, child) {
          if (carrinho.destinoSelecionado == null) {
            return const Center(
              child: Text(
                'Nenhum pacote calculado ainda.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumo da Viagem',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 24),
                    _buildResumoItem('Destino:', carrinho.destinoSelecionado!.nome),
                    _buildResumoItem('Diárias:', '${carrinho.nDiarias}'),
                    _buildResumoItem('Acompanhantes:', '${carrinho.nPessoas}'),
                    _buildResumoItem('Forma de Pagamento:', carrinho.formaPagamento),
                    if (carrinho.formaPagamento == 'PIX')
                      _buildResumoItem('Desconto:', '10%'),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'VALOR TOTAL:',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'R\$ ${carrinho.total.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        // Lógica para confirmar a reserva
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Reserva confirmada com sucesso!'),
                          backgroundColor: Colors.green,
                        ));
                        carrinho.limpar();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('Confirmar Reserva'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResumoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.black54)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}



