import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:karaoke_musico/negocio/almacenamiento.dart';
import 'package:karaoke_musico/negocio/procesadortexto.dart';
import 'package:karaoke_musico/vista/ayudantes/acordestexteditingcontroller.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:karaoke_musico/vista/pantallalistaarchivos.dart';
import 'package:karaoke_musico/negocio/acordes.dart';

class PantallaKaraokeMusico extends StatefulWidget {
  const PantallaKaraokeMusico({super.key});

  @override
  State<PantallaKaraokeMusico> createState() => _PantallaKaraokeMusicoState();
}

class _PantallaKaraokeMusicoState extends State<PantallaKaraokeMusico> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _shouldListenContinuously = false;
  bool _isRestartingLoop = false;

  late AcordesTextEditingController _textController;
  late ScrollController _scrollController;

  List<String> _songLines = [];
  List<GlobalKey> _lineKeys = [];
  int _currentLineIndex = 0;

  bool _isKaraokeActive = false;

  // Tamaño de fuente fijo en 12.0 px
  final double _fixedFontSize = 12.0;

  String? _currentLoadedFileName;

  List<String> _listaAcordesDisponibles = [
    // Familia A
    'A', 'Am', 'A7', 'Am7', 'Amaj7', 'Asus4', 'Asus2', 'Adim', 'Adim7',
    'Aaug', 'Am7b5', 'A6', 'Am6', 'A9', 'Am9', 'Amaj9', 'Aadd9', 'A5',
    'A7sus4', 'A13',

    // Familia A#
    'A#', 'A#m', 'A#7', 'A#m7', 'A#maj7', 'A#sus4', 'A#sus2', 'A#dim',
    'A#dim7', 'A#aug', 'A#m7b5', 'A#6', 'A#m6', 'A#9', 'A#m9', 'A#maj9',
    'A#add9', 'A#5', 'A#7sus4', 'A#13',

    // Familia Ab
    'Ab', 'Abm', 'Ab7', 'Abm7', 'Abmaj7', 'Absus4', 'Absus2', 'Abdim',
    'Abdim7', 'Abaug', 'Abm7b5', 'Ab6', 'Abm6', 'Ab9', 'Abm9', 'Abmaj9',
    'Abadd9', 'Ab5', 'Ab7sus4', 'Ab13',

    // Familia B
    'B', 'Bm', 'B7', 'Bm7', 'Bmaj7', 'Bsus4', 'Bsus2', 'Bdim', 'Bdim7',
    'Baug', 'Bm7b5', 'B6', 'Bm6', 'B9', 'Bm9', 'Bmaj9', 'Badd9', 'B5',
    'B7sus4', 'B13',

    // Familia Bb
    'Bb', 'Bbm', 'Bb7', 'Bbm7', 'Bbmaj7', 'Bbsus4', 'Bbsus2', 'Bbdim',
    'Bbdim7', 'Bbaug', 'Bbm7b5', 'Bb6', 'Bbm6', 'Bb9', 'Bbm9', 'Bbmaj9',
    'Bbadd9', 'Bb5', 'Bb7sus4', 'Bb13',

    // Familia C
    'C', 'Cm', 'C7', 'Cm7', 'Cmaj7', 'Csus4', 'Csus2', 'Cdim', 'Cdim7',
    'Caug', 'Cm7b5', 'C6', 'Cm6', 'C9', 'Cm9', 'Cmaj9', 'Cadd9', 'C5',
    'C7sus4', 'C13',

    // Familia C#
    'C#', 'C#m', 'C#7', 'C#m7', 'C#maj7', 'C#sus4', 'C#sus2', 'C#dim',
    'C#dim7', 'C#aug', 'C#m7b5', 'C#6', 'C#m6', 'C#9', 'C#m9', 'C#maj9',
    'C#add9', 'C#5', 'C#7sus4', 'C#13',

    // Cb (poco común; equivale a B)
    'Cb',

    // Familia D
    'D', 'Dm', 'D7', 'Dm7', 'Dmaj7', 'Dsus4', 'Dsus2', 'Ddim', 'Ddim7',
    'Daug', 'Dm7b5', 'D6', 'Dm6', 'D9', 'Dm9', 'Dmaj9', 'Dadd9', 'D5',
    'D7sus4', 'D13',

    // Familia D#
    'D#', 'D#m', 'D#7', 'D#m7', 'D#maj7', 'D#sus4', 'D#sus2', 'D#dim',
    'D#dim7', 'D#aug', 'D#m7b5', 'D#6', 'D#m6', 'D#9', 'D#m9', 'D#maj9',
    'D#add9', 'D#5', 'D#7sus4', 'D#13',

    // Familia Db
    'Db', 'Dbm', 'Db7', 'Dbm7', 'Dbmaj7', 'Dbsus4', 'Dbsus2', 'Dbdim',
    'Dbdim7', 'Dbaug', 'Dbm7b5', 'Db6', 'Dbm6', 'Db9', 'Dbm9', 'Dbmaj9',
    'Dbadd9', 'Db5', 'Db7sus4', 'Db13',

    // Familia E
    'E', 'Em', 'E7', 'Em7', 'Emaj7', 'Esus4', 'Esus2', 'Edim', 'Edim7',
    'Eaug', 'Em7b5', 'E6', 'Em6', 'E9', 'Em9', 'Emaj9', 'Eadd9', 'E5',
    'E7sus4', 'E13',

    // Familia Eb
    'Eb', 'Ebm', 'Eb7', 'Ebm7', 'Ebmaj7', 'Ebsus4', 'Ebsus2', 'Ebdim',
    'Ebdim7', 'Ebaug', 'Ebm7b5', 'Eb6', 'Ebm6', 'Eb9', 'Ebm9', 'Ebmaj9',
    'Ebadd9', 'Eb5', 'Eb7sus4', 'Eb13',

    // Familia F
    'F', 'Fm', 'F7', 'Fm7', 'Fmaj7', 'Fsus4', 'Fsus2', 'Fdim', 'Fdim7',
    'Faug', 'Fm7b5', 'F6', 'Fm6', 'F9', 'Fm9', 'Fmaj9', 'Fadd9', 'F5',
    'F7sus4', 'F13',

    // Familia F#
    'F#', 'F#m', 'F#7', 'F#m7', 'F#maj7', 'F#sus4', 'F#sus2', 'F#dim',
    'F#dim7', 'F#aug', 'F#m7b5', 'F#6', 'F#m6', 'F#9', 'F#m9', 'F#maj9',
    'F#add9', 'F#5', 'F#7sus4', 'F#13',

    // Familia G
    'G', 'Gm', 'G7', 'Gm7', 'Gmaj7', 'Gsus4', 'Gsus2', 'Gdim', 'Gdim7',
    'Gaug', 'Gm7b5', 'G6', 'Gm6', 'G9', 'Gm9', 'Gmaj9', 'Gadd9', 'G5',
    'G7sus4', 'G13',

    // Familia G#
    'G#', 'G#m', 'G#7', 'G#m7', 'G#maj7', 'G#sus4', 'G#sus2', 'G#dim',
    'G#dim7', 'G#aug', 'G#m7b5', 'G#6', 'G#m6', 'G#9', 'G#m9', 'G#maj9',
    'G#add9', 'G#5', 'G#7sus4', 'G#13',

    // Familia Gb
    'Gb', 'Gbm', 'Gb7', 'Gbm7', 'Gbmaj7', 'Gbsus4', 'Gbsus2', 'Gbdim',
    'Gbdim7', 'Gbaug', 'Gbm7b5', 'Gb6', 'Gbm6', 'Gb9', 'Gbm9', 'Gbmaj9',
    'Gbadd9', 'Gb5', 'Gb7sus4', 'Gb13',

    // Slash chords (bajos invertidos) más comunes
    'Gm/A', 'Am/G', 'Am/C', 'Am/F#',
    'Am/E', 'Am/D', 'Am/B',
    'C/E', 'C/G', 'C/B', 'C/A',
    'D/F#', 'D/A', 'D/C', 'D/B',
    'E/G#', 'E/B', 'E/D', 'E/A',
    'F/A', 'F/C', 'F/E', 'F/G',
    'G/B', 'G/D', 'G/F#', 'G/E', 'G/C',
    'A/C#', 'A/E', 'A/G', 'A/F#',
    'B/D#', 'B/F#', 'B/A',
    'Bm/D', 'Bm/F#', 'Bm/A', 'Bm/G',
    'Cm/Eb', 'Cm/G', 'Cm/Bb', 'Cm/A',
    'Dm/F', 'Dm/A', 'Dm/C', 'Dm/G',
    'Em/G', 'Em/B', 'Em/D', 'Em/A', 'Em/C',
    'Fm/Ab', 'Fm/C', 'Fm/Eb',
    'Gm/Bb', 'Gm/D', 'Gm/F', 'Gm/C',
    'G7/B', 'G7/F', 'G7/D', 'D7/F#', 'D7/C',
    'C7/E', 'C7/Bb', 'A7/C#', 'A7/G',
    'E7/G#', 'E7/D', 'B7/D#', 'B7/A',
  ];

  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _scrollController = ScrollController();
    _textController = AcordesTextEditingController(text: '');

    _cargarAcordesDesdeAssets();
  }

  @override
  void dispose() {
    _ocultarIntelliSense();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _cargarAcordesDesdeAssets() async {
    try {
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = json.decode(manifestContent);

      Set<String> acordesSet = Set.from(_listaAcordesDisponibles);
      manifestMap.keys.forEach((String key) {
        if (key.startsWith('assets/acordes/') && key.endsWith('.jpg')) {
          String fileName = key.split('/').last;
          String acordeName = fileName.replaceAll('.jpg', '');
          acordeName = Uri.decodeComponent(acordeName);
          acordesSet.add(acordeName);
        }
      });

      if (mounted) {
        setState(() {
          _listaAcordesDisponibles = acordesSet.toList();
          _listaAcordesDisponibles.sort((a, b) => a.compareTo(b));
        });
      }
    } catch (e) {
      // Conserva la lista de respaldo
    }
  }

  void _evaluarIntelliSense() {
    final textoActual = _textController.text;
    final cursorPosition = _textController.selection.baseOffset;

    if (cursorPosition < 0) {
      _ocultarIntelliSense();
      return;
    }

    int inicio = cursorPosition;
    while (inicio > 0 &&
        !textoActual[inicio - 1].trim().isEmpty &&
        textoActual[inicio - 1] != '\n') {
      inicio--;
    }
    String palabraActual = textoActual.substring(inicio, cursorPosition).trim();

    if (palabraActual.isEmpty || palabraActual.length > 6) {
      _ocultarIntelliSense();
      return;
    }

    final String query = palabraActual.toLowerCase();
    final sugerencias = _listaAcordesDisponibles
        .where((acorde) => acorde.toLowerCase().startsWith(query))
        .toList();

    if (sugerencias.isEmpty) {
      _ocultarIntelliSense();
      return;
    }

    if (_overlayEntry == null) {
      _overlayEntry = _crearOverlayEntry(
        sugerencias,
        inicio,
        palabraActual.length,
      );
      Overlay.of(context).insert(_overlayEntry!);
    } else {
      _overlayEntry!.markNeedsBuild();
    }
  }

  void _ocultarIntelliSense() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _crearOverlayEntry(
    List<String> sugerencias,
    int inicioPalabra,
    int longitudPalabra,
  ) {
    return OverlayEntry(
      builder: (context) => Positioned(
        width: 165,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(12, 54),
          child: Material(
            elevation: 10.0,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 190),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFC5CAE9), width: 1.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  shrinkWrap: true,
                  itemCount: sugerencias.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final acorde = sugerencias[index];
                    return ListTile(
                      dense: true,
                      visualDensity: const VisualDensity(vertical: -2),
                      leading: const Icon(
                        Icons.music_note_rounded,
                        size: 16,
                        color: Color(0xFF0288D1),
                      ),
                      title: Text(
                        acorde,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                          fontFamily: 'monospace',
                          fontSize: 13,
                        ),
                      ),
                      onTap: () {
                        final text = _textController.text;
                        final selection = _textController.selection;
                        if (selection.baseOffset >= 0) {
                          int start = selection.baseOffset - longitudPalabra;
                          int end = selection.baseOffset;

                          String nuevoTexto = text.replaceRange(
                            start,
                            end,
                            '$acorde ',
                          );
                          _textController.value = TextEditingValue(
                            text: nuevoTexto,
                            selection: TextSelection.collapsed(
                              offset: start + acorde.length + 1,
                            ),
                          );
                        }
                        _ocultarIntelliSense();
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _normalizeString(String input) {
    var result = input.toLowerCase();
    const withDiacritics = 'áéíóúüñ';
    const withoutDiacritics = 'aeiouun';
    for (int i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }
    return result;
  }

  void _nuevoArchivo() {
    _ocultarIntelliSense();
    if (_textController.text.trim().isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.note_add_outlined, color: Color(0xFF283593)),
              SizedBox(width: 10),
              Text('Nuevo Archivo'),
            ],
          ),
          content: const Text(
            '¿Deseas limpiar el cuadro de texto para crear una nueva canción? Se perderá el texto no guardado.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _textController.clear();
                  _currentLoadedFileName = null;
                });
                Navigator.pop(context);
              },
              child: const Text('Sí, limpiar'),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _textController.clear();
        _currentLoadedFileName = null;
      });
    }
  }

  void _handleSaveButton() {
    _ocultarIntelliSense();
    String textToSave = _textController.text.trim();
    if (textToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Text(
            'El cuadro de texto está vacío. Escribe algo primero.',
          ),
        ),
      );
      return;
    }

    if (_currentLoadedFileName != null) {
      saveSongToFile(context, mounted, _currentLoadedFileName!, textToSave);
    } else {
      _showSaveDialog();
    }
  }

  void _showSaveDialog() {
    String textToSave = _textController.text.trim();
    TextEditingController fileNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.save_outlined, color: Color(0xFF283593)),
              SizedBox(width: 10),
              Text('Guardar Canción'),
            ],
          ),
          content: TextField(
            controller: fileNameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nombre del archivo',
              hintText: 'Ej: mi_cancion',
              suffixText: '.tlp',
              filled: true,
              fillColor: const Color(0xFFF6F8FC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                String fileName = fileNameController.text.trim();
                if (fileName.isEmpty) {
                  fileName = 'cancion_${DateTime.now().millisecondsSinceEpoch}';
                }

                if (!fileName.endsWith('.tlp')) {
                  fileName += '.tlp';
                }

                Navigator.pop(context);

                setState(() {
                  _currentLoadedFileName = fileName;
                });

                await saveSongToFile(context, mounted, fileName, textToSave);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _openFileExplorer() async {
    _ocultarIntelliSense();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PantallaListaArchivos()),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        _textController.text = result['content'] ?? '';
        _currentLoadedFileName = result['name'];
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Text('Canción cargada: $_currentLoadedFileName'),
        ),
      );
    }
  }

  void _toggleKaraoke() {
    _ocultarIntelliSense();
    if (!_isKaraokeActive) {
      String rawText = _textController.text;
      if (rawText.trim().isEmpty) return;

      setState(() {
        _songLines = rawText.split('\n');
        _lineKeys = List.generate(_songLines.length, (index) => GlobalKey());
        _currentLineIndex = 0;
        _isKaraokeActive = true;
        _shouldListenContinuously = true;
      });

      _initAndListen();
    } else {
      _shouldListenContinuously = false;
      _isRestartingLoop = false;
      _speech.stop();
      setState(() {
        _isListening = false;
        _isKaraokeActive = false;
      });
    }
  }

  void _initAndListen() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if ((status == 'notListening' || status == 'done') &&
            _shouldListenContinuously &&
            !_isRestartingLoop) {
          _safeRestartListening();
        }
      },
      onError: (val) {
        if (_shouldListenContinuously && !_isRestartingLoop) {
          _safeRestartListening();
        }
      },
    );

    if (available) {
      setState(() => _isListening = true);
      _startListeningLoop();
    } else {
      setState(() {
        _isListening = false;
        _isKaraokeActive = false;
        _shouldListenContinuously = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Text(
            'No se pudo acceder al micrófono o el reconocimiento de voz no está disponible.',
          ),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _safeRestartListening() {
    if (!_shouldListenContinuously || _isRestartingLoop) return;
    _isRestartingLoop = true;

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || !_shouldListenContinuously) {
        _isRestartingLoop = false;
        return;
      }
      _isRestartingLoop = false;
      _startListeningLoop();
    });
  }

  void _startListeningLoop() {
    if (!_shouldListenContinuously || _speech.isListening) return;

    _speech.listen(
      onResult: (val) {
        String spokenWord = val.recognizedWords.trim();
        if (spokenWord.isNotEmpty) {
          String firstWord = spokenWord.split(' ').last;
          _searchWordInSong(firstWord);
        }
      },
      localeId: 'es_ES',
      listenFor: const Duration(minutes: 10),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      cancelOnError: false,
      listenMode: stt.ListenMode.dictation,
    );
  }

  void _scrollToCurrentLine(int index) {
    if (index < 0 || index >= _lineKeys.length) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _lineKeys[index].currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _seleccionarLineaManual(int index) {
    if (index < 0 || index >= _songLines.length) return;
    setState(() {
      _currentLineIndex = index;
    });
    _scrollToCurrentLine(index);
  }

  void _searchWordInSong(String word) {
    if (_songLines.isEmpty) return;

    String normalizedWord = _normalizeString(word);
    if (normalizedWord.length < 2) return;

    int maxIndex = (_currentLineIndex + 4).clamp(0, _songLines.length - 1);
    int minIndex = (_currentLineIndex - 2).clamp(0, _songLines.length - 1);

    for (int i = _currentLineIndex; i <= maxIndex; i++) {
      String line = _songLines[i];
      if (line.trim().isEmpty || esLineaDeAcordes(line)) continue;
      if (_normalizeString(line).contains(normalizedWord)) {
        if (i != _currentLineIndex) {
          setState(() {
            _currentLineIndex = i;
          });
          _scrollToCurrentLine(i);
        }
        return;
      }
    }

    for (int i = _currentLineIndex - 1; i >= minIndex; i--) {
      String line = _songLines[i];
      if (line.trim().isEmpty || esLineaDeAcordes(line)) continue;
      if (_normalizeString(line).contains(normalizedWord)) {
        if (i != _currentLineIndex) {
          setState(() {
            _currentLineIndex = i;
          });
          _scrollToCurrentLine(i);
        }
        return;
      }
    }
  }

  Widget _buildSemitoneButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Tooltip(
            message: tooltip,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(icon, size: 20, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String tituloCancion = _currentLoadedFileName != null
        ? _currentLoadedFileName!.replaceAll('.tlp', '')
        : 'Nueva tablatura';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _isKaraokeActive
            ? const Color(0xFF0F1322)
            : const Color(0xFF283593),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _isKaraokeActive
                    ? Icons.graphic_eq_rounded
                    : Icons.queue_music_rounded,
                size: 20,
                color: _isKaraokeActive
                    ? const Color(0xFF4FC3F7)
                    : Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Karaoke Músico',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _isKaraokeActive
                        ? 'En vivo • $tituloCancion'
                        : tituloCancion,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!_isKaraokeActive) ...[
            _buildSemitoneButton(
              icon: Icons.exposure_minus_1,
              tooltip: 'Bajar 1 semitono',
              onPressed: () {
                transponerCancion(context, -1, _textController);
                setState(() {});
              },
            ),
            _buildSemitoneButton(
              icon: Icons.exposure_plus_1,
              tooltip: 'Subir 1 semitono',
              onPressed: () {
                transponerCancion(context, 1, _textController);
                setState(() {});
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onSelected: (value) {
                switch (value) {
                  case 'nuevo':
                    _nuevoArchivo();
                    break;
                  case 'formatear':
                    setState(() {
                      formatearTablatura(context, _textController);
                    });
                    break;
                  case 'abrir':
                    _openFileExplorer();
                    break;
                  case 'abrir_externo':
                    setState(() {
                      openExternalFile(
                        context,
                        _textController,
                        _currentLoadedFileName,
                        mounted,
                      );
                    });
                    break;
                  case 'guardar':
                    _handleSaveButton();
                    break;
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem(
                  value: 'nuevo',
                  child: Row(
                    children: [
                      Icon(Icons.note_add_outlined, color: Color(0xFF283593)),
                      SizedBox(width: 10),
                      Text('Nuevo archivo'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'formatear',
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_fix_high_outlined,
                        color: Color(0xFF0288D1),
                      ),
                      SizedBox(width: 10),
                      Text('Formatear tablatura'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'abrir',
                  child: Row(
                    children: [
                      Icon(
                        Icons.library_music_outlined,
                        color: Color(0xFF283593),
                      ),
                      SizedBox(width: 10),
                      Text('Canciones guardadas'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'abrir_externo',
                  child: Row(
                    children: [
                      Icon(
                        Icons.folder_open_outlined,
                        color: Color(0xFF283593),
                      ),
                      SizedBox(width: 10),
                      Text('Abrir archivo .tlp...'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'guardar',
                  child: Row(
                    children: [
                      Icon(Icons.save_outlined, color: Color(0xFF2E7D32)),
                      SizedBox(width: 10),
                      Text('Guardar canción'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      backgroundColor: _isKaraokeActive
          ? const Color(0xFF0F1322)
          : const Color(0xFFF3F5FA),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
        child: Column(
          children: [
            Expanded(
              child: !_isKaraokeActive
                  ? CompositedTransformTarget(
                      link: _layerLink,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFDCE1EF)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1A237E).withOpacity(0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _textController,
                          maxLines: null,
                          expands: true,
                          scrollController: ScrollController(),
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: _fixedFontSize,
                            height: 1.45,
                            color: const Color(0xFF1E2433),
                          ),
                          decoration: InputDecoration(
                            hintText: 'Escribe o pega aquí la letra y los acordes de tu canción...\n\nEjemplo:\nC              G\nTu letra aquí abajo...',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                            contentPadding: const EdgeInsets.all(16),
                            border: InputBorder.none,
                          ),
                          onChanged: (value) {
                            _evaluarIntelliSense();
                          },
                          onTap: () {
                            _evaluarIntelliSense();
                          },
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF151A30), Color(0xFF101426)],
                        ),
                        border: Border.all(
                          color: const Color(0xFF283154),
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final spacerHeight = constraints.maxHeight / 2 - 25;
                          final availableLineWidth = (constraints.maxWidth - 40)
                              .clamp(100.0, double.infinity);

                          return ListView.builder(
                            controller: _scrollController,
                            itemCount: _songLines.length + 2,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return SizedBox(
                                  height: spacerHeight > 0 ? spacerHeight : 50,
                                );
                              }
                              if (index == _songLines.length + 1) {
                                return SizedBox(
                                  height: spacerHeight > 0 ? spacerHeight : 50,
                                );
                              }

                              int lineIndex = index - 1;
                              bool isCurrent = lineIndex == _currentLineIndex;
                              String currentLineText = _songLines[lineIndex];
                              bool esAcordeLine = esLineaDeAcordes(
                                currentLineText,
                              );

                              Widget lineContent = esAcordeLine
                                  ? SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: RegExp(r'(\s+|\S+)')
                                            .allMatches(currentLineText)
                                            .map((match) {
                                              final token = match.group(0)!;
                                              if (token.trim().isNotEmpty &&
                                                  esLineaDeAcordes(token)) {
                                                return InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  onTap: () =>
                                                      mostrarImagenAcorde(
                                                        context,
                                                        token,
                                                      ),
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 5,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: const Color(
                                                          0xFF4FC3F7,
                                                        ).withOpacity(0.55),
                                                        width: 0.8,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      color: const Color(
                                                        0xFF0288D1,
                                                      ).withOpacity(0.22),
                                                    ),
                                                    child: Text(
                                                      token,
                                                      style: TextStyle(
                                                        fontSize:
                                                            _fixedFontSize,
                                                        fontFamily: 'monospace',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: const Color(
                                                          0xFF4FC3F7,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              } else {
                                                return Text(
                                                  token,
                                                  style: TextStyle(
                                                    fontSize: _fixedFontSize,
                                                    fontFamily: 'monospace',
                                                    color: Colors.white38,
                                                  ),
                                                );
                                              }
                                            })
                                            .toList(),
                                      ),
                                    )
                                  : SizedBox(
                                      width: availableLineWidth,
                                      child: Text(
                                        currentLineText.isEmpty
                                            ? ' '
                                            : currentLineText,
                                        softWrap: true,
                                        style: TextStyle(
                                          fontSize: isCurrent
                                              ? _fixedFontSize + 1.5
                                              : _fixedFontSize,
                                          fontFamily: 'monospace',
                                          height: 1.35,
                                          fontWeight: isCurrent
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: isCurrent
                                              ? Colors.white
                                              : Colors.white.withOpacity(0.72),
                                        ),
                                      ),
                                    );

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                key: _lineKeys[lineIndex],
                                width: double.infinity,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: isCurrent
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFF3949AB),
                                            Color(0xFF5E35B1),
                                          ],
                                        )
                                      : null,
                                  border: isCurrent
                                      ? Border.all(
                                          color: const Color(0xFF9FA8DA)
                                              .withOpacity(0.6),
                                          width: 1,
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: isCurrent
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF3949AB)
                                                .withOpacity(0.45),
                                            blurRadius: 10,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: esAcordeLine
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5,
                                        ),
                                        child: lineContent,
                                      )
                                    : InkWell(
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: () =>
                                            _seleccionarLineaManual(lineIndex),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          child: lineContent,
                                        ),
                                      ),
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleKaraoke,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Icon(
          _isListening ? Icons.stop_circle_outlined : Icons.mic_rounded,
          color: Colors.white,
        ),
        label: Text(
          _isListening ? 'Detener' : 'Iniciar',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
            color: Colors.white,
          ),
        ),
        backgroundColor: _isListening
            ? const Color(0xFFD32F2F)
            : const Color(0xFF0288D1),
      ),
    );
  }
}
