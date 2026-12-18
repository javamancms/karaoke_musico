import 'package:flutter/material.dart';
import 'package:karaoke_musico/negocio/acordes.dart';


class AcordesTextEditingController extends TextEditingController {
  AcordesTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<InlineSpan> children = [];
    final lines = text.split('\n');

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];

      if (esLineaDeAcordes(line)) {
        // Dividimos la línea respetando espacios para pintar de azul solo los tokens de acordes
        final RegExp exp = RegExp(r'(\s+|\S+)');
        final matches = exp.allMatches(line);

        for (final match in matches) {
          final String token = match.group(0)!;
          final bool esAcordeValido = token.trim().isNotEmpty && esLineaDeAcordes(token);

          children.add(
            TextSpan(
              text: token,
              style: esAcordeValido
                  ? style?.copyWith(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    )
                  : style,
            ),
          );
        }
      } else {
        // Si no es línea de acordes (es letra normal), se dibuja con el estilo normal
        children.add(
          TextSpan(
            text: line,
            style: style,
          ),
        );
      }

      // Volver a agregar el salto de línea excepto después de la última línea
      if (i < lines.length - 1) {
        children.add(TextSpan(text: '\n', style: style));
      }
    }

    return TextSpan(style: style, children: children);
  }
}