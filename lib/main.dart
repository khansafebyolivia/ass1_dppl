import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AudioPage(),
    );
  }
}

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  final player = AudioPlayer();
  double volume = 1;

  @override
  void initState() {
    super.initState();

    player.setAudioSource(
      ConcatenatingAudioSource(
        children: [
          AudioSource.asset('assets/DPR IAN - Nerves.mp3'),
          AudioSource.asset('assets/DPR IAN - Blueberries.mp3'),
        ],
      ),
    );

    player.setLoopMode(LoopMode.off);
    player.setSpeed(1.0);
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Simple Audio Test")),

      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Image.asset(
            'assets/cover.jpg',
            height: 220,
            width: 220,
            fit: BoxFit.cover,
          ),

          const SizedBox(height: 20),

          /// play / pause
          StreamBuilder<PlayerState>(
            stream: player.playerStateStream,
            builder: (context, snapshot) {
              final playing = snapshot.data?.playing ?? false;

              return IconButton(
                iconSize: 60,
                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                onPressed: () {
                  if (playing) {
                    player.pause();
                  } else {
                    player.play();
                  }
                },
              );
            },
          ),

          /// next / previous
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: () {
                  player.seekToPrevious();
                },
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: () {
                  player.seekToNext();
                },
              ),
            ],
          ),

          /// progress bar
          StreamBuilder<Duration>(
            stream: player.positionStream,
            builder: (context, snapshot) {
              final pos = snapshot.data ?? Duration.zero;
              final dur = player.duration ?? Duration.zero;

              return Slider(
                value: pos.inSeconds.toDouble(),
                max: dur.inSeconds > 0 ? dur.inSeconds.toDouble() : 1,
                onChanged: (value) {
                  player.seek(Duration(seconds: value.toInt()));
                },
              );
            },
          ),

          /// volume
          Slider(
            value: volume,
            onChanged: (value) {
              setState(() {
                volume = value;
              });
              player.setVolume(value);
            },
          ),
        ],
      ),
    );
  }
}