import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart';

typedef ModelDownloadProgress = void Function(double progress);

class LocalSpeechRecognizer {
  LocalSpeechRecognizer({Dio? dio}) : _dio = dio ?? Dio();

  static const _modelBaseUrl =
      'https://huggingface.co/csukuangfj/sherpa-onnx-zipformer-small-en-2023-06-26/resolve/main';
  static const _modelFiles = [
    'encoder-epoch-99-avg-1.int8.onnx',
    'decoder-epoch-99-avg-1.onnx',
    'joiner-epoch-99-avg-1.int8.onnx',
    'tokens.txt',
  ];

  final Dio _dio;

  Future<String> transcribe(
    String audioPath, {
    ModelDownloadProgress? onModelDownloadProgress,
  }) async {
    final modelPaths = await _ensureModel(onModelDownloadProgress);
    return Isolate.run(() => _transcribeInIsolate(audioPath, modelPaths));
  }

  Future<List<String>> _ensureModel(ModelDownloadProgress? onProgress) async {
    final supportDirectory = await getApplicationSupportDirectory();
    final modelDirectory = Directory(
      '${supportDirectory.path}/sherpa-onnx-zipformer-small-en',
    );
    await modelDirectory.create(recursive: true);

    final paths = <String>[];
    for (var index = 0; index < _modelFiles.length; index++) {
      final filename = _modelFiles[index];
      final file = File('${modelDirectory.path}/$filename');
      if (!await file.exists() || await file.length() < 1024) {
        final partialFile = File('${file.path}.part');
        if (await partialFile.exists()) {
          await partialFile.delete();
        }

        try {
          await _dio.download(
            '$_modelBaseUrl/$filename?download=true',
            partialFile.path,
            onReceiveProgress: (received, total) {
              if (total > 0) {
                onProgress?.call(
                  (index + received / total) / _modelFiles.length,
                );
              }
            },
            options: Options(
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(minutes: 5),
            ),
          );

          if (await partialFile.length() < 1024) {
            throw const FormatException('Downloaded model file is too small');
          }
          if (await file.exists()) {
            await file.delete();
          }
          await partialFile.rename(file.path);
        } catch (_) {
          if (await partialFile.exists()) {
            await partialFile.delete();
          }
          rethrow;
        }
      }
      paths.add(file.path);
      onProgress?.call((index + 1) / _modelFiles.length);
    }
    return paths;
  }

  static String _transcribeInIsolate(
      String audioPath, List<String> modelPaths) {
    initBindings();
    final wave = readWave(audioPath);
    if (wave.samples.isEmpty || wave.sampleRate <= 0) {
      throw const FormatException('Could not read the recorded WAV audio');
    }

    final recognizer = OfflineRecognizer(
      OfflineRecognizerConfig(
        model: OfflineModelConfig(
          transducer: OfflineTransducerModelConfig(
            encoder: modelPaths[0],
            decoder: modelPaths[1],
            joiner: modelPaths[2],
          ),
          tokens: modelPaths[3],
          numThreads: 2,
          debug: false,
        ),
      ),
    );
    final stream = recognizer.createStream();
    try {
      stream.acceptWaveform(
        samples: wave.samples,
        sampleRate: wave.sampleRate,
      );
      recognizer.decode(stream);
      return recognizer.getResult(stream).text.trim();
    } finally {
      stream.free();
      recognizer.free();
    }
  }
}
