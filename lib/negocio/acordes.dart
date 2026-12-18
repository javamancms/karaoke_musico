
import 'package:flutter/material.dart';

final Map<String, int> notaAValores = {
    'C': 0,
    'C#': 1,
    'Db': 1,
    'D': 2,
    'D#': 3,
    'Eb': 3,
    'E': 4,
    'F': 5,
    'F#': 6,
    'Gb': 6,
    'G': 7,
    'G#': 8,
    'Ab': 8,
    'A': 9,
    'A#': 10,
    'Bb': 10,
    'B': 11,
  };

  final List<String> escalaCromatica = [
    'C',
    'C#',
    'D',
    'D#',
    'E',
    'F',
    'F#',
    'G',
    'G#',
    'A',
    'A#',
    'B',
  ];

// --- Método para identificar si una línea contiene acordes ---
  
  bool esLineaDeAcordes(String linea) {
    List<String> tokens = linea.trim().split(RegExp(r'\s+'));
    if (tokens.isEmpty) return false;

    int acordesDetectados = 0;
    //final patronAcorde = RegExp(r'^[A-G][#b]?(m|maj|min|dim|aug|sus)?[0-9]*$');//
    final patronAcorde = RegExp(r'^[A-G][#b]?(m|maj|min|dim|aug|sus)?[0-9]*(b5|#5|b9|#9|#11|b13)?(/[A-G][#b]?)?$');

    for (var token in tokens) {
      if (patronAcorde.hasMatch(token)) {
        acordesDetectados++;
      }
    }
    return acordesDetectados >= (tokens.length / 2);
  }

  String _transponerTokenAcorde(String token, int semitonos) {
    final patronAcordeIndividual = RegExp(r'^([A-G][#b]?)(.*)$');
    final match = patronAcordeIndividual.firstMatch(token);
    if (match == null) return token;

    String notaBase = match.group(1)!;
    String sufijo = match.group(2)!;

    if (!notaAValores.containsKey(notaBase)) return token;

    int valorActual = notaAValores[notaBase]!;
    int nuevoValor = (valorActual + semitonos) % 12;
    if (nuevoValor < 0) {
      nuevoValor += 12;
    }

    String nuevaNota = escalaCromatica[nuevoValor];
    return '$nuevaNota$sufijo';
  }

  void transponerCancion(BuildContext context, int semitonos, TextEditingController textController) {
    String textoActual = textController.text;
    if (textoActual.trim().isEmpty) return;

    List<String> lineas = textoActual.split('\n');
    List<String> lineasTranspuestas = [];

    // Patrón flexible para capturar el acorde limpiando posibles caracteres invisibles al inicio
    final patronAcordeIndividual = RegExp(
      r'^[A-G][#b]?(m|maj|min|dim|aug|sus)?[0-9]*$',
    );

    for (var linea in lineas) {
      StringBuffer nuevaLinea = StringBuffer();

      // Separamos por espacios manteniendo los bloques
      final RegExp expTokens = RegExp(r'(\s+|\S+)');
      for (Match match in expTokens.allMatches(linea)) {
        String parte = match.group(0)!;

        // Limpiamos cualquier carácter invisible o espacio oculto alrededor (como \u200B o similares)
        String parteLimpia = parte
            .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
            .trim();

        if (patronAcordeIndividual.hasMatch(parteLimpia)) {
          String transPuesto = _transponerTokenAcorde(parteLimpia, semitonos);
          nuevaLinea.write(parte.replaceFirst(parteLimpia, transPuesto));
        } else {
          nuevaLinea.write(parte);
        }
      }
      lineasTranspuestas.add(nuevaLinea.toString());
    }

   
      textController.text = lineasTranspuestas.join('\n');
  

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          semitonos > 0
              ? 'Tono subido (+$semitonos semitono)'
              : 'Tono bajado ($semitonos semitono)',
        ),
      ),
    );
  }

  // --- Mostrar imagen del acorde en un diálogo modal (.jpg) ---
  void mostrarImagenAcorde(BuildContext context, String acorde) {
    String nombreAcorde = acorde.trim();
    String rutaImagen = 'assets/acordes/$nombreAcorde.jpg';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Acorde: $nombreAcorde', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 220,
                width: 220,
                child: Image.asset(
                  rutaImagen,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text(
                        'Imagen del acorde no disponible',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar'),
              ),
            ),
          ],
        );
      },
    );
  }

  