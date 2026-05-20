import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ShikaApp());
}

class ShikaApp extends StatelessWidget {
  const ShikaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shika',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    MusicPlayerPage(),
    DownloadsPage(),
    PlaylistPage(),
    QuizPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shika'),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
            label: 'Musique',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.download),
            label: 'Telecharger',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.playlist_play),
            label: 'Playlists',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz),
            label: 'Quiz',
          ),
        ],
      ),
    );
  }
}

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({super.key});

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  static const String demoUrl =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

  Future<void> _playMusic() async {
    await _player.play(UrlSource(demoUrl));
    setState(() => _isPlaying = true);
  }

  Future<void> _pauseMusic() async {
    await _player.pause();
    setState(() => _isPlaying = false);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lecteur musique',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.album),
              title: Text('Titre Demo'),
              subtitle: Text('Artiste Demo'),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _isPlaying ? null : _playMusic,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Play'),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _isPlaying ? _pauseMusic : null,
                icon: const Icon(Icons.pause),
                label: const Text('Pause'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DownloadsPage extends StatefulWidget {
  const DownloadsPage({super.key});

  @override
  State<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends State<DownloadsPage> {
  final List<_SongItem> songs = [
    _SongItem(name: 'Afro Beat One'),
    _SongItem(name: 'Congo Vibes'),
    _SongItem(name: 'Ndombolo Mix'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final item = songs[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.music_note),
            title: Text(item.name),
            subtitle: Text(item.downloaded ? 'Telecharge' : 'Non telecharge'),
            trailing: ElevatedButton(
              onPressed: () {
                setState(() {
                  item.downloaded = !item.downloaded;
                });
              },
              child: Text(item.downloaded ? 'Retirer' : 'Telecharger'),
            ),
          ),
        );
      },
    );
  }
}

class PlaylistPage extends StatefulWidget {
  const PlaylistPage({super.key});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  final List<String> playlist = [
    'Morning Motivation',
    'Workout Hits',
    'Relax Evening',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: playlist.length,
      itemBuilder: (context, index) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.queue_music),
            title: Text(playlist[index]),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int score = 0;
  int currentQuestion = 0;

  final List<_Question> questions = const [
    _Question(
      text: 'Quel bouton lance la musique?',
      options: ['Play', 'Pause', 'Stop'],
      correctAnswer: 'Play',
    ),
    _Question(
      text: 'Quel onglet contient les playlists?',
      options: ['Musique', 'Playlists', 'Quiz'],
      correctAnswer: 'Playlists',
    ),
  ];

  void _answer(String choice) {
    if (choice == questions[currentQuestion].correctAnswer) {
      score++;
    }

    if (currentQuestion < questions.length - 1) {
      setState(() => currentQuestion++);
    } else {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Resultat'),
          content: Text('Votre score: $score / ${questions.length}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  score = 0;
                  currentQuestion = 0;
                });
              },
              child: const Text('Recommencer'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[currentQuestion];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.text,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...q.options.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: () => _answer(option),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(option),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SongItem {
  _SongItem({required this.name});

  final String name;
  bool downloaded = false;
}

class _Question {
  const _Question({
    required this.text,
    required this.options,
    required this.correctAnswer,
  });

  final String text;
  final List<String> options;
  final String correctAnswer;
}
