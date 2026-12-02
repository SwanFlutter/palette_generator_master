// ignore_for_file: deprecated_member_use


import 'package:material_ui/material_ui.dart';
import 'package:palette_generator_master/palette_generator_master.dart';

class ProfessionalPaletteExample extends StatefulWidget {
  const ProfessionalPaletteExample({super.key});

  @override
  State<ProfessionalPaletteExample> createState() =>
      _ProfessionalPaletteExampleState();
}

class _ProfessionalPaletteExampleState
    extends State<ProfessionalPaletteExample> {
  PaletteGeneratorMaster? palette;
  bool loading = true;
  final String imagePath = 'assets/eva.png';

  @override
  void initState() {
    super.initState();
    _generatePalette();
  }

  Future<void> _generatePalette() async {
    setState(() => loading = true);

    // Using improved method for accurate color extraction
    final gen = await PaletteGeneratorMaster.fromImageProvider(
      AssetImage(imagePath),
      maximumColorCount: 24, // Increased count for better accuracy
    );

    setState(() {
      palette = gen;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Professional dark theme
      appBar: AppBar(
        title: const Text('Professional Color Extraction'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display original image
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (palette?.vibrantColor?.color ?? Colors.black)
                                    .withValues(alpha: 0.5),
                            blurRadius: 30,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          imagePath,
                          height: 250,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  const Text(
                    'Vibrant Colors (Fixed)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Display corrected Vibrant colors
                  _buildColorRow('Vibrant (Accent)', palette?.vibrantColor),
                  _buildColorRow('Light Vibrant', palette?.lightVibrantColor),
                  _buildColorRow('Dark Vibrant', palette?.darkVibrantColor),

                  const SizedBox(height: 30),
                  const Text(
                    'All Extracted Swatches',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 15),

                  // Display all extracted colors
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: palette!.paletteColors
                        .map((p) => _buildColorCircle(p))
                        .toList(),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _generatePalette,
        backgroundColor: palette?.vibrantColor?.color ?? Colors.blue,
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildColorRow(String title, PaletteColorMaster? paletteColor) {
    final color = paletteColor?.color ?? Colors.grey;
    final hex =
        '#${color.value.toRadixString(16).toUpperCase().padLeft(8, '0').substring(2)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                hex,
                style: const TextStyle(
                  color: Colors.white60,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const Spacer(),
          if (paletteColor != null)
            Text(
              'Pop: ${paletteColor.population}',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildColorCircle(PaletteColorMaster p) {
    return Tooltip(
      message: 'Population: ${p.population}',
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: p.color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
      ),
    );
  }
}
