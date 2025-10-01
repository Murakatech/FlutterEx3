import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de IMC',
      debugShowCheckedModeBanner: false, // Remove o banner de debug
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const IMCCalculator(title: 'Calculadora de IMC'),
    );
  }
}

class IMCCalculator extends StatefulWidget {
  const IMCCalculator({super.key, required this.title});

  final String title;

  @override
  State<IMCCalculator> createState() => _IMCCalculatorState();
}

class _IMCCalculatorState extends State<IMCCalculator>
    with TickerProviderStateMixin {
  final TextEditingController _pesoController = TextEditingController();
  final TextEditingController _alturaController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  late AnimationController _buttonAnimationController;
  late AnimationController _resultAnimationController;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _resultFadeAnimation;
  late Animation<Offset> _resultSlideAnimation;
  
  double _imc = 0;
  String _classificacao = '';
  bool _calculoRealizado = false;

  @override
  void initState() {
    super.initState();
    
    // Configuração das animações
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _buttonScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _buttonAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _resultFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _resultAnimationController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ));
    
    _resultSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _resultAnimationController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    _resultAnimationController.dispose();
    _pesoController.dispose();
    _alturaController.dispose();
    super.dispose();
  }

  // Função para calcular o IMC
  double calcularIMC(double peso, double altura) {
    return peso / (altura * altura);
  }

  // Função para classificar o IMC
  String classificarIMC(double imc) {
    if (imc < 18.5) {
      return 'Abaixo do peso';
    } else if (imc < 25) {
      return 'Normal';
    } else if (imc < 30) {
      return 'Sobrepeso';
    } else {
      return 'Obesidade';
    }
  }

  // Função para obter a cor baseada na classificação
  Color _getClassificacaoColor() {
    switch (_classificacao) {
      case 'Abaixo do peso':
        return const Color(0xFF3498DB);
      case 'Normal':
        return const Color(0xFF2ECC71);
      case 'Sobrepeso':
        return const Color(0xFFF39C12);
      case 'Obesidade':
        return const Color(0xFFE74C3C);
      default:
        return Colors.black;
    }
  }

  // Função para obter o ícone baseado na classificação
  IconData _getClassificacaoIcon() {
    switch (_classificacao) {
      case 'Abaixo do peso':
        return Icons.trending_down;
      case 'Normal':
        return Icons.check_circle;
      case 'Sobrepeso':
        return Icons.warning;
      case 'Obesidade':
        return Icons.error;
      default:
        return Icons.info;
    }
  }

  void _calcular() {
    // Fecha o teclado
    FocusScope.of(context).unfocus();
    
    if (_formKey.currentState!.validate()) {
      // Animação do botão
      _buttonAnimationController.forward().then((_) {
        _buttonAnimationController.reverse();
      });
      
      setState(() {
        double peso = double.parse(_pesoController.text.replaceAll(',', '.'));
        double altura = double.parse(_alturaController.text.replaceAll(',', '.'));
        
        _imc = calcularIMC(peso, altura);
        _classificacao = classificarIMC(_imc);
        _calculoRealizado = true;
      });
      
      // Anima o resultado
      _resultAnimationController.forward();
    }
  }

  void _limpar() {
    setState(() {
      _pesoController.clear();
      _alturaController.clear();
      _imc = 0;
      _classificacao = '';
      _calculoRealizado = false;
    });
    
    _resultAnimationController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6C63FF),
              Color(0xFF9C88FF),
              Color(0xFFB8A9FF),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Header
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.monitor_weight,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Calculadora de IMC',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Descubra seu Índice de Massa Corporal',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Card principal
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Campo Peso
                        _buildInputField(
                          controller: _pesoController,
                          label: 'Peso',
                          hint: 'Ex: 70.5',
                          suffix: 'kg',
                          icon: Icons.monitor_weight_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, informe seu peso';
                            }
                            double? peso = double.tryParse(value.replaceAll(',', '.'));
                            if (peso == null || peso <= 0 || peso > 300) {
                              return 'Informe um peso válido (entre 1 e 300 kg)';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Campo Altura
                        _buildInputField(
                          controller: _alturaController,
                          label: 'Altura',
                          hint: 'Ex: 1.75',
                          suffix: 'm',
                          icon: Icons.height,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, informe sua altura';
                            }
                            double? altura = double.tryParse(value.replaceAll(',', '.'));
                            if (altura == null || altura <= 0 || altura > 3) {
                              return 'Informe uma altura válida (entre 0.1 e 3 metros)';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Botões
                        Row(
                          children: [
                            Expanded(
                              child: ScaleTransition(
                                scale: _buttonScaleAnimation,
                                child: _buildAnimatedButton(
                                  onPressed: _calcular,
                                  text: 'CALCULAR',
                                  color: const Color(0xFF6C63FF),
                                  icon: Icons.calculate,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildAnimatedButton(
                                onPressed: _limpar,
                                text: 'LIMPAR',
                                color: const Color(0xFF95A5A6),
                                icon: Icons.refresh,
                              ),
                            ),
                          ],
                        ),
                        
                        // Resultado
                        if (_calculoRealizado) ...[
                          const SizedBox(height: 32),
                          SlideTransition(
                            position: _resultSlideAnimation,
                            child: FadeTransition(
                              opacity: _resultFadeAnimation,
                              child: _buildResultCard(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF6C63FF),
              size: 20,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          hintStyle: TextStyle(color: Colors.grey[400]),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        validator: validator,
      ),
    );
  }

  Widget _buildAnimatedButton({
    required VoidCallback onPressed,
    required String text,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getClassificacaoColor().withOpacity(0.1),
            _getClassificacaoColor().withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getClassificacaoColor().withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getClassificacaoColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              _getClassificacaoIcon(),
              size: 32,
              color: _getClassificacaoColor(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Seu IMC',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _imc.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getClassificacaoColor(),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _classificacao,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
