import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const ZizaDramaApp());

const gold = Color(0xFFE4B64B);
const bg = Color(0xFF101014);

class Drama {
  Drama({required this.title, required this.description, required this.language, required this.filePath});
  final String title, description, language, filePath;
}

class ZizaDramaApp extends StatelessWidget {
  const ZizaDramaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Ziza Drama',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: gold, centerTitle: false),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFF202027),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Drama> dramas = [];
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [catalog(), discover(), admin(), profile()];
    return Scaffold(
      appBar: AppBar(title: const Text('ZIZA DRAMA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2))),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1B1B22), indicatorColor: gold.withOpacity(.2),
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Découvrir'),
          NavigationDestination(icon: Icon(Icons.video_library_outlined), label: 'Publier'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  Widget catalog() => ListView(padding: const EdgeInsets.all(18), children: [
    Container(
      padding: const EdgeInsets.all(20), height: 175,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF513719), Color(0xFF17171D)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
        Text('LES HISTOIRES QUI VOUS MARQUENT', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.4)),
        SizedBox(height: 8), Text('Vos dramas.\nVos émotions.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      ]),
    ),
    const SizedBox(height: 22),
    const Text('À découvrir', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    if (dramas.isEmpty) const EmptyState() else ...dramas.map((d) => Card(
      color: const Color(0xFF202027), child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFF3A3020), child: Icon(Icons.movie, color: gold)),
        title: Text(d.title), subtitle: Text('${d.language} • ${d.description}', maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.play_circle_fill, color: gold), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(drama: d))),
      ),
    )),
  ]);

  Widget discover() => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Découvrir les dramas', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 14),
    Wrap(spacing: 8, runSpacing: 8, children: ['Romance', 'Famille', 'Action', 'Suspense', 'Comédie', 'Drame'].map((s) => Chip(label: Text(s), backgroundColor: const Color(0xFF29252A))).toList()),
    const SizedBox(height: 20),
    const Text('Langues disponibles', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
    const Text('Français  •  English'),
    const SizedBox(height: 18),
    const Text('Les séries ajoutées apparaîtront automatiquement dans le catalogue.', style: TextStyle(color: Colors.white70)),
  ]);

  Widget admin() => AddDramaPage(onAdd: (d) => setState(() => dramas.insert(0, d)));

  Widget profile() => const Center(child: Padding(padding: EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    CircleAvatar(radius: 38, backgroundColor: Color(0xFF3A3020), child: Icon(Icons.person, size: 40, color: gold)),
    SizedBox(height: 14), Text('Bienvenue sur Ziza Drama', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    SizedBox(height: 8), Text('Ton espace de divertissement en français et en anglais.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
  ])));
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF202027), borderRadius: BorderRadius.circular(16)),
    child: const Column(children: [Icon(Icons.video_collection_outlined, size: 42, color: gold), SizedBox(height: 10), Text('Aucune série pour le moment', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 5), Text('Ajoute ta première vidéo depuis l’onglet Publier.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60))]),
  );
}

class AddDramaPage extends StatefulWidget {
  const AddDramaPage({super.key, required this.onAdd});
  final ValueChanged<Drama> onAdd;
  @override
  State<AddDramaPage> createState() => _AddDramaPageState();
}
class _AddDramaPageState extends State<AddDramaPage> {
  final title = TextEditingController(), description = TextEditingController();
  String language = 'Français';
  XFile? video;
  Future<void> chooseVideo() async {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked != null) setState(() => video = picked);
  }
  void publish() {
    if (title.text.trim().isEmpty || video == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajoute un titre et sélectionne une vidéo.'))); return;
    }
    widget.onAdd(Drama(title: title.text.trim(), description: description.text.trim().isEmpty ? 'Mini-série' : description.text.trim(), language: language, filePath: video!.path));
    title.clear(); description.clear(); setState(() => video = null);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Épisode ajouté au catalogue de cette session.')));
  }
  @override
  void dispose() { title.dispose(); description.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Espace de publication', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 6), const Text('Ajoute une vidéo personnelle à ton catalogue.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 20), TextField(controller: title, decoration: const InputDecoration(labelText: 'Titre de la série ou de l’épisode')),
    const SizedBox(height: 12), TextField(controller: description, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
    const SizedBox(height: 12), DropdownButtonFormField<String>(value: language, decoration: const InputDecoration(labelText: 'Langue'), items: const [DropdownMenuItem(value: 'Français', child: Text('Français')), DropdownMenuItem(value: 'English', child: Text('English'))], onChanged: (v) => setState(() => language = v ?? 'Français')),
    const SizedBox(height: 16), OutlinedButton.icon(onPressed: chooseVideo, icon: const Icon(Icons.video_file), label: Text(video == null ? 'Choisir une vidéo sur le téléphone' : 'Vidéo sélectionnée : ${video!.name}')),
    const SizedBox(height: 16), FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.all(15)), onPressed: publish, icon: const Icon(Icons.publish), label: const Text('Ajouter au catalogue')),
    const SizedBox(height: 14), const Text('Prototype : les vidéos ajoutées restent dans la mémoire de cette session. Un serveur sécurisé sera nécessaire pour les conserver et les partager entre utilisateurs.', style: TextStyle(color: Colors.white54, fontSize: 12)),
  ]);
}

class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, required this.drama});
  final Drama drama;
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}
class _PlayerPageState extends State<PlayerPage> {
  late final VideoPlayerController controller;
  bool ready = false;
  @override
  void initState() { super.initState(); controller = VideoPlayerController.file(File(widget.drama.filePath))..initialize().then((_) { if (mounted) setState(() => ready = true); }); }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.drama.title)),
    body: Center(child: ready ? AspectRatio(aspectRatio: controller.value.aspectRatio, child: Stack(alignment: Alignment.center, children: [VideoPlayer(controller), IconButton.filled(onPressed: () => setState(() => controller.value.isPlaying ? controller.pause() : controller.play()), iconSize: 42, icon: Icon(controller.value.isPlaying ? Icons.pause : Icons.play_arrow))])) : const CircularProgressIndicator(color: gold)),
  );
}
