import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class WidgetAudio extends StatefulWidget {
  final TextEditingController controller;
  final void Function(String texte)? onTexteChange;

  const WidgetAudio({
    super.key,
    required this.controller,
    this.onTexteChange,
  });

  @override
  State<WidgetAudio> createState() => _WidgetAudioState();
}

class _WidgetAudioState extends State<WidgetAudio> {
  final SpeechToText _speech = SpeechToText();
  bool _initialise = false;
  bool _enregistrement = false;
  String _statut = "Appuyez sur le micro pour démarrer";
  String _texteFinal = "";

  @override
  void initState() {
    super.initState();
    _initialiser();
  }

  Future<void> _initialiser() async {
    final permission = await Permission.microphone.request();
    if (permission != PermissionStatus.granted) {
      setState(() => _statut = "Permission micro refusée");
      return;
    }

    _initialise = await _speech.initialize(
      onError: (err) {
        setState(() => _statut = "Erreur : ${err.errorMsg}");
      },
      onStatus: (s) {
        if (s == "notListening" && _enregistrement) {
          setState(() => _enregistrement = false);
        }
      },
    );

    if (!_initialise) {
      setState(() => _statut = "Reconnaissance vocale indisponible");
    } else {
      setState(() => _statut = "Prêt — appuyez sur le micro");
    }
  }

  Future<void> _demarrer() async {
    if (!_initialise) return;

    _texteFinal = widget.controller.text.isNotEmpty
        ? "${widget.controller.text} "
        : "";

    setState(() {
      _enregistrement = true;
      _statut = "Enregistrement... parlez";
    });

    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: "fr_FR",
        listenFor: const Duration(minutes: 5),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (result) {
        final reconnu = result.recognizedWords;
        widget.controller.text = _texteFinal + reconnu;
        widget.controller.selection = TextSelection.fromPosition(
          TextPosition(offset: widget.controller.text.length),
        );
        widget.onTexteChange?.call(widget.controller.text);

        if (result.finalResult) {
          _texteFinal = "${widget.controller.text} ";
        }
      },
    );
  }

  Future<void> _arreter() async {
    await _speech.stop();
    setState(() {
      _enregistrement = false;
      _statut = "Terminé — vous pouvez corriger le texte";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _initialise && !_enregistrement ? _demarrer : null,
                icon: const Icon(Icons.mic),
                label: const Text("Démarrer"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _enregistrement ? _arreter : null,
                icon: const Icon(Icons.stop),
                label: const Text("Arrêter"),
              ),
              const SizedBox(width: 12),
              if (_enregistrement)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.red,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _statut,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
