import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

// Main entry point
void main() {
  runApp(const ColorMatchGame());
}

class ColorMatchGame extends StatelessWidget {
  const ColorMatchGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Match Challenge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  // Game state variables
  late List<Color> _targetColors;
  late List<Color> _playerColors;
  int _score = 0;
  int _level = 1;
  int _timeLeft = 60;
  bool _isPlaying = false;
  bool _gameOver = false;
  
  // Random generator for colors and patterns
  final Random _random = Random();
  
  // Animation controllers
  late AnimationController _gameTimerController;
  late AnimationController _pulseController;
  
  // Background patterns
  late List<List<double>> _backgroundPatterns;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize animations
    _gameTimerController = AnimationController(
      duration: const Duration(minutes: 1),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    
    // Generate initial background patterns
    _generateBackgroundPatterns();
    
    // Initialize game colors
    _initializeGame();
  }
  
  // Method to generate random background patterns
  void _generateBackgroundPatterns() {
    _backgroundPatterns = [];
    
    // Generate 20-30 random pattern points (based on screen size)
    int patternCount = 20 + _random.nextInt(11);
    
    for (int i = 0; i < patternCount; i++) {
      _backgroundPatterns.add([
        _random.nextDouble() * 100, // x position (%)
        _random.nextDouble() * 100, // y position (%)
        _random.nextDouble() * 50 + 20, // size
        _random.nextDouble() * 360, // rotation
      ]);
    }
  }
  
  // Generate a random color with good contrast
  Color _generateRandomColor() {
    return Color.fromRGBO(
      _random.nextInt(200) + 55, // R: 55-255 (avoid too dark)
      _random.nextInt(200) + 55, // G: 55-255
      _random.nextInt(200) + 55, // B: 55-255
      1.0,
    );
  }
  
  // Initialize game state
  void _initializeGame() {
    _targetColors = List.generate(4, (index) => _generateRandomColor());
    _playerColors = List.generate(4, (index) => Colors.grey.shade300);
    _score = 0;
    _level = 1;
    _timeLeft = 60;
    _isPlaying = false;
    _gameOver = false;
    _generateBackgroundPatterns();
  }
  
  // Start the game
  void _startGame() {
    setState(() {
      _isPlaying = true;
      _gameOver = false;
      _timeLeft = 60;
    });
    
    // Start game timer
    _gameTimerController.forward().whenComplete(() {
      setState(() {
        _isPlaying = false;
        _gameOver = true;
      });
    });
    
    // Update timer every second
    _gameTimerController.addListener(() {
      setState(() {
        _timeLeft = 60 - (_gameTimerController.value * 60).round();
      });
    });
    
    // Generate new target colors
    _generateNewTarget();
  }
  
  // Generate new target colors for matching
  void _generateNewTarget() {
    setState(() {
      _targetColors = List.generate(4, (index) => _generateRandomColor());
      _playerColors = List.generate(4, (index) => Colors.grey.shade300);
    });
  }
  
  // Handle color selection by player
  void _selectColor(int index) {
    if (!_isPlaying || _gameOver) return;
    
    setState(() {
      _playerColors[index] = _generateRandomColor();
    });
    
    // Check if all colors are selected
    if (!_playerColors.contains(Colors.grey.shade300)) {
      _checkMatch();
    }
  }
  
  // Check if player colors match target colors
  void _checkMatch() {
    // Calculate similarity score (simplified color distance)
    double similarity = 0;
    for (int i = 0; i < 4; i++) {
      similarity += _colorSimilarity(_targetColors[i], _playerColors[i]);
    }
    
    similarity = similarity / 4; // Average similarity
    
    // Award points based on similarity
    int points = (similarity * 100).round();
    
    setState(() {
      _score += points;
      
      // Level up every 500 points
      if (_score >= _level * 500) {
        _level++;
      }
    });
    
    // Animate the match
    _pulseController.forward(from: 0);
    
    // Generate new target after delay
    Future.delayed(const Duration(milliseconds: 800), _generateNewTarget);
  }
  
  // Calculate color similarity (simplified)
  double _colorSimilarity(Color c1, Color c2) {
    final diffR = (c1.red - c2.red).abs() / 255;
    final diffG = (c1.green - c2.green).abs() / 255;
    final diffB = (c1.blue - c2.blue).abs() / 255;
    
    return 1.0 - ((diffR + diffG + diffB) / 3);
  }
  
  // Restart game
  void _restartGame() {
    _gameTimerController.reset();
    _initializeGame();
    _startGame();
  }
  
  @override
  void dispose() {
    _gameTimerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive design based on screen size
          bool isLargeScreen = constraints.maxWidth > 600;
          bool isPortrait = constraints.maxHeight > constraints.maxWidth;
          
          return Stack(
            children: [
              // Dynamic Background
              _buildDynamicBackground(),
              
              // Game Content
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(isLargeScreen ? 24.0 : 16.0),
                  child: Column(
                    children: [
                      // Header with Score and Timer
                      _buildHeader(isLargeScreen),
                      
                      const SizedBox(height: 20),
                      
                      // Game Title
                      Text(
                        'COLOR MATCH CHALLENGE',
                        style: TextStyle(
                          fontSize: isLargeScreen ? 32 : 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2),
                      
                      Expanded(
                        child: isPortrait && !isLargeScreen
                            ? _buildPortraitLayout()
                            : _buildLandscapeLayout(isLargeScreen),
                      ),
                      
                      // Game Controls
                      _buildControls(isLargeScreen),
                    ],
                  ),
                ),
              ),
              
              // Game Over Overlay
              if (_gameOver) _buildGameOverOverlay(),
            ],
          );
        },
      ),
    );
  }
  
  // Build dynamic background with random patterns
  Widget _buildDynamicBackground() {
    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.deepPurple.shade900.withOpacity(0.8),
            Colors.blue.shade900.withOpacity(0.8),
            Colors.purple.shade900.withOpacity(0.8),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _BackgroundPainter(
          patterns: _backgroundPatterns,
          random: _random,
        ),
      ),
    );
  }
  
  // Build game header
  Widget _buildHeader(bool isLargeScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Score Display
        _buildStatCard(
          icon: Icons.emoji_events,
          value: '$_score',
          label: 'SCORE',
          isLargeScreen: isLargeScreen,
        ),
        
        // Level Display
        _buildStatCard(
          icon: Icons.star,
          value: '$_level',
          label: 'LEVEL',
          isLargeScreen: isLargeScreen,
        ),
        
        // Timer Display
        _buildStatCard(
          icon: Icons.timer,
          value: '$_timeLeft',
          label: 'TIME',
          isLargeScreen: isLargeScreen,
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }
  
  // Build a stat card
  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required bool isLargeScreen,
  }) {
    return Container(
      padding: EdgeInsets.all(isLargeScreen ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: isLargeScreen ? 28 : 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isLargeScreen ? 24 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: isLargeScreen ? 12 : 10,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
  
  // Build portrait layout (mobile)
  Widget _buildPortraitLayout() {
    return Column(
      children: [
        // Target Colors
        Expanded(
          child: _buildColorSection(
            title: 'MATCH THESE COLORS',
            colors: _targetColors,
            interactive: false,
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Player Colors
        Expanded(
          child: _buildColorSection(
            title: 'YOUR COLORS',
            colors: _playerColors,
            interactive: true,
          ),
        ),
      ],
    );
  }
  
  // Build landscape layout (tablet/desktop)
  Widget _buildLandscapeLayout(bool isLargeScreen) {
    return Row(
      children: [
        // Target Colors
        Expanded(
          child: _buildColorSection(
            title: 'MATCH THESE COLORS',
            colors: _targetColors,
            interactive: false,
          ),
        ),
        
        SizedBox(width: isLargeScreen ? 40 : 20),
        
        // Player Colors
        Expanded(
          child: _buildColorSection(
            title: 'YOUR COLORS',
            colors: _playerColors,
            interactive: true,
          ),
        ),
      ],
    );
  }
  
  // Build a color selection section
  Widget _buildColorSection({
    required String title,
    required List<Color> colors,
    required bool interactive,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: 20),
        
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            padding: const EdgeInsets.all(20),
            itemCount: 4,
            itemBuilder: (context, index) {
              return _buildColorTile(
                color: colors[index],
                index: index,
                interactive: interactive,
              );
            },
          ),
        ),
      ],
    );
  }
  
  // Build individual color tile
  Widget _buildColorTile({
    required Color color,
    required int index,
    required bool interactive,
  }) {
    return GestureDetector(
      onTap: interactive ? () => _selectColor(index) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 15,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: interactive && color == Colors.grey.shade300
            ? const Icon(
                Icons.add,
                size: 40,
                color: Colors.white,
              )
            : null,
      ).animate(
        onPlay: (controller) => controller.repeat(reverse: true),
      ).scale(
        begin: 1,
        end: interactive ? 1.05 : 1.02,
        duration: 2.seconds,
        curve: Curves.easeInOut,
      ),
    );
  }
  
  // Build game controls
  Widget _buildControls(bool isLargeScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Start/Restart Button
          ElevatedButton.icon(
            onPressed: _isPlaying ? null : _startGame,
            icon: Icon(
              _isPlaying ? Icons.play_arrow : Icons.play_circle_fill,
              size: isLargeScreen ? 28 : 24,
            ),
            label: Text(
              _isPlaying ? 'GAME RUNNING' : 'START GAME',
              style: TextStyle(fontSize: isLargeScreen ? 18 : 16),
            ),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: isLargeScreen ? 32 : 24,
                vertical: isLargeScreen ? 20 : 16,
              ),
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          
          // Restart Button
          ElevatedButton.icon(
            onPressed: _restartGame,
            icon: Icon(
              Icons.replay,
              size: isLargeScreen ? 28 : 24,
            ),
            label: Text(
              'RESTART',
              style: TextStyle(fontSize: isLargeScreen ? 18 : 16),
            ),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: isLargeScreen ? 32 : 24,
                vertical: isLargeScreen ? 20 : 16,
              ),
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Build game over overlay
  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade800,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.shade300.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GAME OVER!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 20),
              
              Text(
                'Final Score: $_score',
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.yellow,
                ),
              ),
              
              Text(
                'Level Reached: $_level',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.lightBlue,
                ),
              ),
              
              const SizedBox(height: 30),
              
              ElevatedButton.icon(
                onPressed: _restartGame,
                icon: const Icon(Icons.replay_circle_filled),
                label: const Text('PLAY AGAIN'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
            ],
          ),
        ).animate().scale(duration: 500.ms),
      ),
    );
  }
}

// Custom painter for dynamic background patterns
class _BackgroundPainter extends CustomPainter {
  final List<List<double>> patterns;
  final Random random;
  
  _BackgroundPainter({required this.patterns, required this.random});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    // Draw random shapes in background
    for (final pattern in patterns) {
      final x = size.width * (pattern[0] / 100);
      final y = size.height * (pattern[1] / 100);
      final shapeSize = pattern[2];
      
      // Randomly choose shape type
      final shapeType = random.nextInt(3);
      
      // Random color with transparency
      paint.color = Color.fromRGBO(
        random.nextInt(200) + 55,
        random.nextInt(200) + 55,
        random.nextInt(200) + 55,
        random.nextDouble() * 0.1 + 0.05, // 5-15% opacity
      );
      
      if (shapeType == 0) {
        // Draw circle
        canvas.drawCircle(Offset(x, y), shapeSize, paint);
      } else if (shapeType == 1) {
        // Draw rectangle
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, y),
            width: shapeSize * 2,
            height: shapeSize * 2,
          ),
          paint,
        );
      } else {
        // Draw triangle
        final path = Path()
          ..moveTo(x, y - shapeSize)
          ..lineTo(x + shapeSize, y + shapeSize)
          ..lineTo(x - shapeSize, y + shapeSize)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}