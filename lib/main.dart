import 'package:flutter/material.dart';

void main() {
  runApp(const MotorTreinoApp());
}

class MotorTreinoApp extends StatelessWidget {
  const MotorTreinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const FaseTreinoScreen(),
    );
  }
}

class FaseTreinoScreen extends StatefulWidget {
  const FaseTreinoScreen({super.key});

  @override
  State<FaseTreinoScreen> createState() => _FaseTreinoScreenState();
}

// O TickerProviderStateMixin é necessário para sincronizar a animação com a tela
class _FaseTreinoScreenState extends State<FaseTreinoScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  bool _sucesso = false;

  @override
  void initState() {
    super.initState();
    // Define o tempo que a criança precisa segurar (ex: 3 segundos)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Fica escutando o status da animação
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _sucesso = true;
        });
        // Aqui você pode adicionar o pacote audioplayers depois para tocar um "plim"
        print("Sucesso! Fase concluída.");
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _aoTocarNaTela(TapDownDetails details) {
    if (!_sucesso) {
      _controller.forward(); // Começa a encher a animação
    }
  }

  void _aoSoltarATela(TapUpDetails details) {
    if (!_sucesso) {
      _controller.reverse(); // Esvazia a animação se soltar antes
    }
  }

  void _aoCancelarToque() {
    // Trata o caso de a criança arrastar o dedo para fora do alvo
    if (!_sucesso) {
      _controller.reverse();
    }
  }

  void _resetarFase() {
    setState(() {
      _sucesso = false;
      _controller.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8), // Cor pastel, amigável para TEA
      body: Center(
        child: _sucesso
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star_rounded, size: 120, color: Colors.orange),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _resetarFase,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    ),
                    child: const Text('Próxima Fase', style: TextStyle(fontSize: 24)),
                  )
                ],
              )
            // O GestureDetector é a classe que intercepta os eventos de toque físicos
            : GestureDetector(
                onTapDown: _aoTocarNaTela,
                onTapUp: _aoSoltarATela,
                onTapCancel: _aoCancelarToque,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          // O tamanho do círculo interno cresce conforme o tempo passa
                          width: 250 * _controller.value,
                          height: 250 * _controller.value,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}