import 'package:flutter/material.dart';

void main() => runApp(const JarvisApp());

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jarvis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Goal {
  String title;
  double progress;
  Goal(this.title, this.progress);
}

class Task {
  String title;
  bool done;
  Task(this.title, this.done);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  final List<Goal> goals = [];
  final List<Task> tasks = [];

  Future<String?> askText(String title) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('வேண்டாம்')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('சேர்')),
        ],
      ),
    );
  }

  Future<void> addItem() async {
    final text = await askText(tab == 0 ? 'புதிய இலக்கு' : 'புதிய வேலை');
    if (text == null || text.isEmpty) return;
    setState(() {
      if (tab == 0) {
        goals.add(Goal(text, 0));
      } else {
        tasks.add(Task(text, false));
      }
    });
  }

  Widget goalsView() {
    if (goals.isEmpty) {
      return const Center(child: Text('இலக்குகள் இல்லை. + தொடுங்க'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: goals.length,
      itemBuilder: (context, i) {
        final g = goals[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(g.title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => goals.removeAt(i)),
                    ),
                  ],
                ),
                Slider(
                  value: g.progress,
                  onChanged: (v) => setState(() => g.progress = v),
                ),
                Text('${(g.progress * 100).round()}% முடிந்தது'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget tasksView() {
    if (tasks.isEmpty) {
      return const Center(child: Text('வேலைகள் இல்லை. + தொடுங்க'));
    }
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, i) {
        final t = tasks[i];
        return CheckboxListTile(
          value: t.done,
          onChanged: (v) => setState(() => t.done = v ?? false),
          title: Text(
            t.title,
            style: TextStyle(
                decoration: t.done ? TextDecoration.lineThrough : null),
          ),
          secondary: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => setState(() => tasks.removeAt(i)),
          ),
        );
      },
    );
  }

  Widget summaryView() {
    final doneCount = tasks.where((t) => t.done).length;
    final taskRatio = tasks.isEmpty ? 0.0 : doneCount / tasks.length;
    final goalRatio = goals.isEmpty
        ? 0.0
        : goals.map((g) => g.progress).reduce((a, b) => a + b) / goals.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('இன்றைய வேலைகள்: $doneCount / ${tasks.length}',
            style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: taskRatio, minHeight: 12),
        const SizedBox(height: 32),
        Text('இலக்குகள் சராசரி: ${(goalRatio * 100).round()}%',
            style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: goalRatio, minHeight: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [goalsView(), tasksView(), summaryView()];
    return Scaffold(
      appBar: AppBar(title: const Text('Jarvis')),
      body: pages[tab],
      floatingActionButton: tab == 2
          ? null
          : FloatingActionButton(
              onPressed: addItem,
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.flag), label: 'இலக்குகள்'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'வேலைகள்'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'சுருக்கம்'),
        ],
      ),
    );
  }
}
