import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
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
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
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
  final List<AudioTrack> _personalTracks = [];
  final List<AudioTrack> _artistTracks = [];

  void _addPersonalTracks(List<AudioTrack> tracks) {
    setState(() => _personalTracks.addAll(tracks));
  }

  void _publishArtistTrack(AudioTrack track) {
    setState(() => _artistTracks.insert(0, track));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      MusicPlayerPage(
        personalTracks: _personalTracks,
        onTracksImported: _addPersonalTracks,
      ),
      ArtistPublishingPage(
        publishedTracks: _artistTracks,
        onTrackPublished: _publishArtistTrack,
      ),
      DiscoveryPage(artistTracks: _artistTracks),
      LibraryPage(personalTracks: _personalTracks, artistTracks: _artistTracks),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Shika')),
      body: pages[_selectedIndex],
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
            icon: Icon(Icons.upload_file),
            label: 'Publier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Decouvrir',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Bibliotheque',
          ),
        ],
      ),
    );
  }
}

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({
    super.key,
    required this.personalTracks,
    required this.onTracksImported,
  });

  final List<AudioTrack> personalTracks;
  final ValueChanged<List<AudioTrack>> onTracksImported;

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  AudioTrack? _currentTrack;
  final TextEditingController _radioUrlController = TextEditingController();

  Future<void> _importMp3Files() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
      allowMultiple: true,
    );

    if (result == null) {
      return;
    }

    final tracks = result.files
        .where((file) => file.path != null)
        .map(
          (file) => AudioTrack(
            title: file.name.replaceAll(
              RegExp(r'\.mp3$', caseSensitive: false),
              '',
            ),
            artist: 'Fichier personnel',
            source: file.path!,
            sourceType: AudioSourceType.localFile,
          ),
        )
        .toList();

    if (tracks.isNotEmpty) {
      widget.onTracksImported(tracks);
    }
  }

  Future<void> _playTrack(AudioTrack track) async {
    final source = track.sourceType == AudioSourceType.onlineRadio
        ? UrlSource(track.source)
        : DeviceFileSource(track.source);
    await _player.play(source);
    setState(() {
      _currentTrack = track;
      _isPlaying = true;
    });
  }

  Future<void> _playOnlineRadio() async {
    final url = _radioUrlController.text.trim();
    if (url.isEmpty) {
      return;
    }

    await _playTrack(
      AudioTrack(
        title: 'Radio en ligne',
        artist: 'Flux radio externe',
        source: url,
        sourceType: AudioSourceType.onlineRadio,
      ),
    );
  }

  Future<void> _pauseMusic() async {
    await _player.pause();
    setState(() => _isPlaying = false);
  }

  @override
  void dispose() {
    _player.dispose();
    _radioUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('Lecteur de musique'),
        const SizedBox(height: 12),
        const Text(
          'Importez vos propres fichiers MP3 depuis votre telephone. Shika ne fournit pas les chansons dans le lecteur personnel.',
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _importMp3Files,
          icon: const Icon(Icons.audio_file),
          label: const Text('Importer MP3'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _radioUrlController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'URL de radio en ligne',
            prefixIcon: Icon(Icons.radio),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _playOnlineRadio,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Lire radio'),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: _isPlaying ? _pauseMusic : null,
              icon: const Icon(Icons.pause),
              label: const Text('Pause'),
            ),
          ],
        ),
        if (_currentTrack != null) ...[
          const SizedBox(height: 12),
          Text('Lecture: ${_currentTrack!.title}'),
        ],
        const SizedBox(height: 20),
        const _SectionTitle('Fichiers importes'),
        const SizedBox(height: 8),
        if (widget.personalTracks.isEmpty)
          const _EmptyState(
            icon: Icons.library_add,
            text: 'Aucun MP3 importe pour le moment.',
          )
        else
          ...widget.personalTracks.map(
            (track) => Card(
              child: ListTile(
                leading: const Icon(Icons.music_note),
                title: Text(track.title),
                subtitle: Text(track.artist),
                trailing: IconButton(
                  tooltip: 'Lire',
                  onPressed: () => _playTrack(track),
                  icon: const Icon(Icons.play_arrow),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ArtistPublishingPage extends StatefulWidget {
  const ArtistPublishingPage({
    super.key,
    required this.publishedTracks,
    required this.onTrackPublished,
  });

  final List<AudioTrack> publishedTracks;
  final ValueChanged<AudioTrack> onTrackPublished;

  @override
  State<ArtistPublishingPage> createState() => _ArtistPublishingPageState();
}

class _ArtistPublishingPageState extends State<ArtistPublishingPage> {
  final TextEditingController _artistNameController = TextEditingController();
  final TextEditingController _legalNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _countryCityController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _mainArtistController = TextEditingController();
  final TextEditingController _featuredArtistsController =
      TextEditingController();
  final TextEditingController _genreController = TextEditingController();
  final TextEditingController _languageController = TextEditingController();
  final TextEditingController _releaseDateController = TextEditingController();
  final TextEditingController _lyricsController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _signatureDateController =
      TextEditingController();

  PlatformFile? _audioFile;
  PlatformFile? _coverFile;
  String _accountType = 'Artiste';
  bool _explicitContent = false;
  final List<bool> _rightsAccepted = List.filled(6, false);

  static const List<String> _rightsStatements = [
    'Je confirme etre le proprietaire du morceau ou avoir l autorisation legale de le publier.',
    'Je confirme que le beat/instrumental, les voix, les paroles et la pochette ne violent pas les droits d un tiers.',
    'J autorise l application a heberger, diffuser et promouvoir ce morceau.',
    'Je comprends que mon morceau peut etre retire en cas de plainte ou de violation de droits.',
    'Je certifie que les informations fournies sont exactes.',
    'Je comprends que la publication de mon contenu sur la plateforme est actuellement gratuite. Je peux demander le retrait de mon contenu conformement aux conditions d utilisation de la plateforme.',
  ];

  Future<void> _selectTrackFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() => _audioFile = result.files.single);
    }
  }

  Future<void> _selectCoverFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() => _coverFile = result.files.single);
    }
  }

  void _publishTrack() {
    final artistName = _artistNameController.text.trim();
    final legalName = _legalNameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final countryCity = _countryCityController.text.trim();
    final title = _titleController.text.trim();
    final mainArtist = _mainArtistController.text.trim();
    final genre = _genreController.text.trim();
    final language = _languageController.text.trim();
    final releaseDate = _releaseDateController.text.trim();
    final fullName = _fullNameController.text.trim();
    final signatureDate = _signatureDateController.text.trim();
    final acceptedAllRights = _rightsAccepted.every((accepted) => accepted);

    if (artistName.isEmpty ||
        legalName.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        countryCity.isEmpty ||
        title.isEmpty ||
        mainArtist.isEmpty ||
        genre.isEmpty ||
        language.isEmpty ||
        releaseDate.isEmpty ||
        _coverFile?.path == null ||
        _audioFile?.path == null ||
        fullName.isEmpty ||
        signatureDate.isEmpty ||
        !acceptedAllRights) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Remplissez les champs obligatoires et cochez toutes les declarations.',
          ),
        ),
      );
      return;
    }

    widget.onTrackPublished(
      AudioTrack(
        title: title,
        artist: mainArtist,
        source: _audioFile!.path!,
        sourceType: AudioSourceType.localFile,
        isArtistPublication: true,
        legalName: legalName,
        phone: phone,
        email: email,
        countryCity: countryCity,
        accountType: _accountType,
        featuredArtists: _featuredArtistsController.text.trim(),
        genre: genre,
        language: language,
        releaseDate: releaseDate,
        coverPath: _coverFile!.path!,
        lyrics: _lyricsController.text.trim(),
        explicitContent: _explicitContent,
        signedBy: fullName,
        signedAt: signatureDate,
      ),
    );

    _clearForm();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Morceau envoye pour publication.')),
    );
  }

  void _clearForm() {
    for (final controller in [
      _artistNameController,
      _legalNameController,
      _phoneController,
      _emailController,
      _countryCityController,
      _titleController,
      _mainArtistController,
      _featuredArtistsController,
      _genreController,
      _languageController,
      _releaseDateController,
      _lyricsController,
      _fullNameController,
      _signatureDateController,
    ]) {
      controller.clear();
    }

    setState(() {
      _audioFile = null;
      _coverFile = null;
      _accountType = 'Artiste';
      _explicitContent = false;
      for (var i = 0; i < _rightsAccepted.length; i++) {
        _rightsAccepted[i] = false;
      }
    });
  }

  @override
  void dispose() {
    for (final controller in [
      _artistNameController,
      _legalNameController,
      _phoneController,
      _emailController,
      _countryCityController,
      _titleController,
      _mainArtistController,
      _featuredArtistsController,
      _genreController,
      _languageController,
      _releaseDateController,
      _lyricsController,
      _fullNameController,
      _signatureDateController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('Publication artiste'),
        const SizedBox(height: 12),
        const Text('Formulaire artiste - Upload musique'),
        const SizedBox(height: 16),
        const _SectionTitle('1. Informations artiste'),
        const SizedBox(height: 12),
        _FormTextField(
          controller: _artistNameController,
          label: 'Nom d artiste',
          icon: Icons.person,
        ),
        _FormTextField(
          controller: _legalNameController,
          label: 'Nom legal',
          icon: Icons.badge,
        ),
        _FormTextField(
          controller: _phoneController,
          label: 'Telephone',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
        ),
        _FormTextField(
          controller: _emailController,
          label: 'Email',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
        ),
        _FormTextField(
          controller: _countryCityController,
          label: 'Pays / ville',
          icon: Icons.location_city,
        ),
        DropdownButtonFormField<String>(
          initialValue: _accountType,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Type de compte',
            prefixIcon: Icon(Icons.business_center),
          ),
          items: const ['Artiste', 'Manager', 'Label']
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _accountType = value);
            }
          },
        ),
        const SizedBox(height: 24),
        const _SectionTitle('2. Informations du morceau'),
        const SizedBox(height: 12),
        _FormTextField(
          controller: _titleController,
          label: 'Titre du morceau',
          icon: Icons.music_note,
        ),
        _FormTextField(
          controller: _mainArtistController,
          label: 'Artiste principal',
          icon: Icons.record_voice_over,
        ),
        _FormTextField(
          controller: _featuredArtistsController,
          label: 'Artistes invites',
          icon: Icons.group,
          requiredField: false,
        ),
        _FormTextField(
          controller: _genreController,
          label: 'Genre musical',
          icon: Icons.library_music,
        ),
        _FormTextField(
          controller: _languageController,
          label: 'Langue',
          icon: Icons.language,
        ),
        _FormTextField(
          controller: _releaseDateController,
          label: 'Date de sortie',
          icon: Icons.calendar_month,
        ),
        OutlinedButton.icon(
          onPressed: _selectCoverFile,
          icon: const Icon(Icons.image),
          label: Text(_coverFile?.name ?? 'Choisir cover / pochette'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _selectTrackFile,
          icon: const Icon(Icons.attach_file),
          label: Text(_audioFile?.name ?? 'Choisir fichier audio MP3/WAV'),
        ),
        const SizedBox(height: 12),
        _FormTextField(
          controller: _lyricsController,
          label: 'Paroles, optionnel',
          icon: Icons.notes,
          requiredField: false,
          maxLines: 4,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Explicit content'),
          subtitle: Text(_explicitContent ? 'Oui' : 'Non'),
          value: _explicitContent,
          onChanged: (value) => setState(() => _explicitContent = value),
        ),
        const SizedBox(height: 24),
        const _SectionTitle('3. Droits et autorisation'),
        const SizedBox(height: 8),
        for (var i = 0; i < _rightsStatements.length; i++)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _rightsAccepted[i],
            title: Text(_rightsStatements[i]),
            onChanged: (value) {
              setState(() => _rightsAccepted[i] = value ?? false);
            },
          ),
        const SizedBox(height: 16),
        const _SectionTitle('4. Signature'),
        const SizedBox(height: 12),
        _FormTextField(
          controller: _fullNameController,
          label: 'Nom complet',
          icon: Icons.drive_file_rename_outline,
        ),
        _FormTextField(
          controller: _signatureDateController,
          label: 'Date',
          icon: Icons.event,
        ),
        const SizedBox(height: 12),
        const Text(
          'Signature numerique : J accepte les conditions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'En envoyant ce morceau, vous declarez disposer de tous les droits necessaires pour sa publication et sa diffusion sur l application.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _publishTrack,
          icon: const Icon(Icons.cloud_upload),
          label: const Text('Envoyer le morceau'),
        ),
        const SizedBox(height: 24),
        const _SectionTitle('Morceaux envoyes'),
        const SizedBox(height: 8),
        if (widget.publishedTracks.isEmpty)
          const _EmptyState(
            icon: Icons.upload_file,
            text: 'Aucun morceau artiste envoye.',
          )
        else
          ...widget.publishedTracks.map(
            (track) => Card(
              child: ListTile(
                leading: const Icon(Icons.album),
                title: Text(track.title),
                subtitle: Text(
                  '${track.artist} - ${track.genre} - ${track.releaseDate}',
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key, required this.artistTracks});

  final List<AudioTrack> artistTracks;

  @override
  Widget build(BuildContext context) {
    final features = [
      _FeatureItem(
        icon: Icons.radio,
        title: 'Radio en ligne',
        description: 'Diffuser des radios externes sans heberger de musique.',
      ),
      _FeatureItem(
        icon: Icons.person_search,
        title: 'Decouverte artistes',
        description:
            'Profils, albums, paroles et concerts pour les artistes locaux.',
      ),
      _FeatureItem(
        icon: Icons.groups,
        title: 'Reseau social musical',
        description: 'Partage de playlists, commentaires et abonnements.',
      ),
      _FeatureItem(
        icon: Icons.mic_external_on,
        title: 'Karaoke',
        description: 'Paroles synchronisees sans fournir les chansons.',
      ),
      _FeatureItem(
        icon: Icons.folder,
        title: 'Bibliotheque musicale',
        description: 'Organisation des morceaux deja presents sur l appareil.',
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: features.length + artistTracks.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: _SectionTitle('Decouvrir'),
          );
        }
        if (index <= features.length) {
          final feature = features[index - 1];
          return Card(
            child: ListTile(
              leading: Icon(feature.icon),
              title: Text(feature.title),
              subtitle: Text(feature.description),
            ),
          );
        }
        if (index == features.length + 1) {
          return const Padding(
            padding: EdgeInsets.only(top: 16, bottom: 8),
            child: _SectionTitle('Artistes locaux'),
          );
        }
        final track = artistTracks[index - features.length - 2];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.album),
            title: Text(track.title),
            subtitle: Text(track.artist),
          ),
        );
      },
    );
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({
    super.key,
    required this.personalTracks,
    required this.artistTracks,
  });

  final List<AudioTrack> personalTracks;
  final List<AudioTrack> artistTracks;

  @override
  Widget build(BuildContext context) {
    final allTracks = [...personalTracks, ...artistTracks];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('Bibliotheque musicale'),
        const SizedBox(height: 12),
        const Text(
          'Organisez les morceaux deja presents sur l appareil et les titres ajoutes par les artistes locaux.',
        ),
        const SizedBox(height: 16),
        if (allTracks.isEmpty)
          const _EmptyState(
            icon: Icons.library_music,
            text: 'La bibliotheque est vide.',
          )
        else
          ...allTracks.map(
            (track) => Card(
              child: ListTile(
                leading: Icon(
                  track.isArtistPublication
                      ? Icons.cloud_done
                      : Icons.sd_storage,
                ),
                title: Text(track.title),
                subtitle: Text(
                  track.isArtistPublication
                      ? 'Publie par ${track.artist}'
                      : 'Import personnel',
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _FormTextField extends StatelessWidget {
  const _FormTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.requiredField = true,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool requiredField;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final suffix = requiredField ? ' *' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: '$label$suffix',
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }
}

class _FeatureItem {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class AudioTrack {
  const AudioTrack({
    required this.title,
    required this.artist,
    required this.source,
    required this.sourceType,
    this.isArtistPublication = false,
    this.legalName = '',
    this.phone = '',
    this.email = '',
    this.countryCity = '',
    this.accountType = '',
    this.featuredArtists = '',
    this.genre = '',
    this.language = '',
    this.releaseDate = '',
    this.coverPath = '',
    this.lyrics = '',
    this.explicitContent = false,
    this.signedBy = '',
    this.signedAt = '',
  });

  final String title;
  final String artist;
  final String source;
  final AudioSourceType sourceType;
  final bool isArtistPublication;
  final String legalName;
  final String phone;
  final String email;
  final String countryCity;
  final String accountType;
  final String featuredArtists;
  final String genre;
  final String language;
  final String releaseDate;
  final String coverPath;
  final String lyrics;
  final bool explicitContent;
  final String signedBy;
  final String signedAt;
}

enum AudioSourceType { localFile, onlineRadio }
