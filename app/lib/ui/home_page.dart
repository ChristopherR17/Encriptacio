import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../services/file_service.dart';
import '../services/crypto_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Encriptació i desencriptació RSA'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: const [
            Expanded(child: EncryptPanel()),
            SizedBox(width: 16),
            Expanded(child: DecryptPanel()),
          ],
        ),
      ),
    );
  }
}

class EncryptPanel extends StatefulWidget {
  const EncryptPanel({super.key});

  @override
  State<EncryptPanel> createState() => _EncryptPanelState();
}

class _EncryptPanelState extends State<EncryptPanel> {
  final fileService = FileService();
  final cryptoService = CryptoService();

  String? publicKeyPath;
  String? fileToEncryptPath;

  final publicKeyController = TextEditingController();
  final fileController = TextEditingController();

  @override
  void dispose() {
    publicKeyController.dispose();
    fileController.dispose();
    super.dispose();
  }

  Future<void> selectPublicKey() async {
    final path = await fileService.pickFile();

    if (path == null) return;

    setState(() {
      publicKeyPath = path;
      publicKeyController.text = p.basename(path);
    });
  }

  Future<void> selectFileToEncrypt() async {
    final path = await fileService.pickFile();

    if (path == null) return;

    setState(() {
      fileToEncryptPath = path;
      fileController.text = p.basename(path);
    });
  }

  Future<void> encryptSelectedFile() async {
    if (publicKeyPath == null || fileToEncryptPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona la clau pública i l’arxiu a encriptar'),
        ),
      );
      return;
    }

    final outputFilePath = '$fileToEncryptPath.enc';

    try {
      await cryptoService.encryptFile(
        inputFilePath: fileToEncryptPath!,
        publicKeyPath: publicKeyPath!,
        outputFilePath: outputFilePath,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Arxiu encriptat correctament: ${p.basename(outputFilePath)}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en encriptar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Encriptar Arxiu',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),

            const Text('Clau pública (RSA):'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: publicKeyController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: selectPublicKey,
                  child: const Text('Selecciona...'),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Text('Arxiu a encriptar:'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: fileController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: selectFileToEncrypt,
                  child: const Text('Navega...'),
                ),
              ],
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: encryptSelectedFile,
                child: const Text('Encripta Arxiu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DecryptPanel extends StatefulWidget {
  const DecryptPanel({super.key});

  @override
  State<DecryptPanel> createState() => _DecryptPanelState();
}

class _DecryptPanelState extends State<DecryptPanel> {
  final fileService = FileService();
  final cryptoService = CryptoService();

  String? privateKeyPath;
  String? fileToDecryptPath;
  String? outputFilePath;

  final privateKeyController = TextEditingController();
  final encryptedFileController = TextEditingController();
  final outputFileController = TextEditingController();

  // @override
  // void initState() {
  //   super.initState();
  //   privateKeyController.text = privateKeyPath!;
  // }

  @override
  void dispose() {
    privateKeyController.dispose();
    encryptedFileController.dispose();
    outputFileController.dispose();
    super.dispose();
  }

  Future<void> selectPrivateKey() async {
    final path = await fileService.pickFile();

    if (path == null) return;

    setState(() {
      privateKeyPath = path;
      privateKeyController.text = p.basename(path);
    });
  }

  Future<void> selectFileToDecrypt() async {
    final path = await fileService.pickFile();

    if (path == null) return;

    setState(() {
      fileToDecryptPath = path;
      encryptedFileController.text = p.basename(path);
    });
  }

  Future<void> selectOutputPath() async {
    final path = await fileService.saveFile(
      defaultFileName: 'document_desxifrat.txt',
    );

    if (path == null) return;

    setState(() {
      outputFilePath = path;
      outputFileController.text = p.basename(path);
    });
  }

  Future<void> decryptSelectedFile() async {
    if (privateKeyPath == null ||
        fileToDecryptPath == null ||
        outputFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecciona la clau privada, l’arxiu xifrat i l’arxiu destí',
          ),
        ),
      );
      return;
    }

    try {
      await cryptoService.decryptFile(
        inputFilePath: fileToDecryptPath!,
        privateKeyPath: privateKeyPath!,
        outputFilePath: outputFilePath!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Arxiu desencriptat correctament: ${p.basename(outputFilePath!)}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en desencriptar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Desencriptar Arxiu',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),

            const Text('Clau privada (RSA):'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: privateKeyController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: selectPrivateKey,
                  child: const Text('Selecciona...'),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Text('Arxiu xifrat:'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: encryptedFileController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: selectFileToDecrypt,
                  child: const Text('Navega...'),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Text('Arxiu desxifrat:'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: outputFileController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: selectOutputPath,
                  child: const Text('Navega...'),
                ),
              ],
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: decryptSelectedFile,
                child: const Text('Desencripta Arxiu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}