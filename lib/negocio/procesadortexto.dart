import 'package:flutter/material.dart';
import 'package:karaoke_musico/negocio/acordes.dart';

int maximoCaracteres(BuildContext context) {
  try {
    int anchoPantalla = int.parse(
      '${((MediaQuery.of(context).size.width) * 0.09).toInt()}',
    );
    return anchoPantalla;
  } catch (e) {
    
    print('error en ancho pantalla: ${e.toString()}');
    return 30;
  }
}

// --- Algoritmo de Formateo de Tablatura ---
void formatearTablatura(
  BuildContext context,
  TextEditingController textController,
) {
  String textoActual = textController.text;
  if (textoActual.trim().isEmpty) return;

  List<String> lineasCrudas = textoActual.split('\n');
  List<String> lineas = [];
  for (var l in lineasCrudas) {
    if (l.trim().isNotEmpty) {
      lineas.add(l.trimRight());
    }
  }

  for (int j = 0; j < lineas.length - 1; j++) {
    if (esLineaDeAcordes(lineas[j]) && esLineaDeAcordes(lineas[j + 1])) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error de Formato'),
          content: const Text(
            'Tablatura incorrecta: Se encontraron dos líneas de acordes consecutivas.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
      return;
    }
  }

  int maxCaracteres = maximoCaracteres(context);

  List<String> lineasProcesadas = [];

  int i = 0;
  while (i < lineas.length) {
    String lineaActual = lineas[i];

    if (i + 1 < lineas.length &&
        esLineaDeAcordes(lineaActual) &&
        !esLineaDeAcordes(lineas[i + 1])) {
      String posibleAcorde = lineas[i];
      String posibleLetra = lineas[i + 1];

      if (posibleLetra.length > maxCaracteres) {
        int mitad = (posibleLetra.length / 2).floor();
        int espacioIdeal = -1;

        for (int c = mitad; c > 0; c--) {
          if (posibleLetra[c] == ' ') {
            espacioIdeal = c;
            break;
          }
        }

        if (espacioIdeal == -1) {
          for (int c = mitad; c < posibleLetra.length; c++) {
            if (posibleLetra[c] == ' ') {
              espacioIdeal = c;
              break;
            }
          }
        }

        if (espacioIdeal != -1) {
          String letraParte1 = posibleLetra
              .substring(0, espacioIdeal)
              .trimRight();
          String letraParte2 = posibleLetra
              .substring(espacioIdeal + 1)
              .trimLeft();

          String acordeParte1 = posibleAcorde.length > espacioIdeal
              ? posibleAcorde.substring(0, espacioIdeal).trimRight()
              : posibleAcorde.trimRight();

          String acordeParte2 = posibleAcorde.length > espacioIdeal
              ? posibleAcorde.substring(espacioIdeal + 1).trimLeft()
              : '';

          if (acordeParte1.isNotEmpty) lineasProcesadas.add(acordeParte1);
          lineasProcesadas.add(letraParte1);
          if (acordeParte2.isNotEmpty) lineasProcesadas.add(acordeParte2);
          lineasProcesadas.add(letraParte2);
        } else {
          lineasProcesadas.add(posibleAcorde.trimRight());
          lineasProcesadas.add(posibleLetra.trimRight());
        }
      } else {
        lineasProcesadas.add(posibleAcorde.trimRight());
        lineasProcesadas.add(posibleLetra.trimRight());
      }
      i += 2;
    } else {
      if (lineaActual.trim().isNotEmpty) {
        lineasProcesadas.add(lineaActual.trimRight());
      }
      i++;
    }
  }

  List<String> lineasRevisadas = [];
  int k = 0;
  while (k < lineasProcesadas.length) {
    if (k < lineasProcesadas.length - 1 &&
        esLineaDeAcordes(lineasProcesadas[k]) &&
        esLineaDeAcordes(lineasProcesadas[k + 1])) {
      String acordeDesplazado = lineasProcesadas[k + 1];
      lineasRevisadas.add(lineasProcesadas[k]);

      if (k + 2 < lineasProcesadas.length) {
        lineasRevisadas.add(lineasProcesadas[k + 2]);
        lineasRevisadas.add(acordeDesplazado);
        k += 3;
      } else {
        lineasRevisadas.add(acordeDesplazado);
        k += 2;
      }
    } else {
      if (lineasProcesadas[k].trim().isNotEmpty) {
        lineasRevisadas.add(lineasProcesadas[k]);
      }
      k++;
    }
  }

  List<String> resultadoFinal = lineasRevisadas
      .where((linea) => linea.trim().isNotEmpty)
      .toList();

  textController.text = resultadoFinal.join('\n');

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Tablatura formateada con éxito')),
  );
}


