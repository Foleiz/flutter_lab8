import 'package:flutter/material.dart';

class BasicLab8 extends StatefulWidget {
  const BasicLab8({super.key});

  @override
  State<BasicLab8> createState() => _BasicLab8State();
}

class _BasicLab8State extends State<BasicLab8> {
  late List<Map<String, dynamic>> _games;

  final List<Map<String, dynamic>> _initialGames = [
    {
      'id': 'g1',
      'title': 'Clairvoyant Expedition 33',
      'subtitle': 'Winner Game of the Year 2025',
      'image': 'https://cdn.thegameawards.com/1/2024/11/expedition33.jpg',
      'selected': false,
    },
    {
      'id': 'g2',
      'title': 'Death standings 2',
      'subtitle': 'Voting closed • 2025',
      'image': 'https://cdn.thegameawards.com/1/2024/11/death_stranding_2-1.jpg',
      'selected': false,
    },
    {
      'id': 'g3',
      'title': 'Donkey kong bananza',
      'subtitle': 'Voting closed • 2025',
      'image': 'https://cdn.thegameawards.com/1/2024/11/donkey_kong_banaza-1.jpg',
      'selected': false,
    },
    {
      'id': 'g4',
      'title': 'Hades II',
      'subtitle': 'Voting closed • 2025',
      'image': 'https://cdn.thegameawards.com/1/2024/11/hades_2.jpg',
      'selected': false,
    },
    {
      'id': 'g5',
      'title': 'Hollw knight: silksong',
      'subtitle': 'Voting closed • 2025',
      'image': 'https://cdn.thegameawards.com/1/2024/11/hollow_knight_silksong-2.jpg',
      'selected': false,
    },
    {
      'id': 'g6',
      'title': 'Kingdom come: deliverance 2',
      'subtitle': 'Voting closed • 2025',
      'image': 'https://cdn.thegameawards.com/1/2024/11/kcd2.jpg',
      'selected': false,
    },
  ];

  Map<String, dynamic>? _lastDeleted;
  int? _lastDeletedIndex;

  @override
  void initState() {
    super.initState();
    _games = _initialGames.map((e) => Map.of(e)).toList();
  }

  Future<void> _resetList() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _games = _initialGames.map((e) => Map.of(e)).toList();
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('List reset')));
  }

  void _deleteItemById(String id) {
    final index = _games.indexWhere((g) => g['id'] == id);
    if (index == -1) return;
    setState(() {
      _lastDeleted = Map.of(_games[index]);
      _lastDeletedIndex = index;
      _games.removeAt(index);
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_lastDeleted!['title']} deleted'),
        action: SnackBarAction(label: 'UNDO', onPressed: () {
          setState(() {
            if (_lastDeletedIndex! <= _games.length) {
              _games.insert(_lastDeletedIndex!, _lastDeleted!);
            } else {
              _games.add(_lastDeleted!);
            }
          });
        }),
      ),
    );
  }

  void _deleteSelected() {
    final count = _games.where((g) => g['selected'] as bool).length;
    setState(() {
      _games.removeWhere((g) => g['selected'] as bool);
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$count items deleted')),
    );
  }

  void _showAddGameDialog() {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    final imageCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add new game'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: subtitleCtrl, decoration: const InputDecoration(labelText: 'Subtitle')),
              TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL (optional)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title is required')));
                  return;
                }
                final newItem = {
                  'id': 'g${DateTime.now().millisecondsSinceEpoch}',
                  'title': title,
                  'subtitle': subtitleCtrl.text.trim().isEmpty ? 'New • 2025' : subtitleCtrl.text.trim(),
                  'image': imageCtrl.text.trim().isEmpty ? 'https://cdn.thegameawards.com/1/2024/11/expedition33.jpg' : imageCtrl.text.trim(),
                  'selected': false,
                };
                setState(() {
                  _games.insert(0, newItem);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Game added')));
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Top Games of 2025 (${_games.where((g) => g['selected'] as bool).length} selected)'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.white]),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_games.length} games', style: Theme.of(context).textTheme.titleMedium),
                  Text('${_games.where((g) => g['selected'] as bool).length} selected', style: TextStyle(color: Colors.grey[700])),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Drag handle to reorder • Swipe left to select • Swipe right to delete', style: TextStyle(fontSize: 12, color: Colors.black54)),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _resetList,
                child: ReorderableListView(
                  padding: const EdgeInsets.all(12),
                  buildDefaultDragHandles: false,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = _games.removeAt(oldIndex);
                      _games.insert(newIndex, item);
                    });
                  },

        children: List.generate(_games.length, (index) {
          final game = _games[index];
          return Dismissible(
            key: ValueKey(game['id']),
            background: Container(
              color: Colors.red.shade600,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: const [
                  Icon(Icons.delete, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            secondaryBackground: Container(
              color: Colors.green.shade600,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Icon(Icons.check, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Select', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.endToStart) {
                // Swipe left -> select (do not dismiss)
                setState(() {
                  game['selected'] = !(game['selected'] as bool);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${game['title']} ${game['selected'] ? 'selected' : 'unselected'}')),
                );
                return false; // prevent actual dismissal
              } else if (direction == DismissDirection.startToEnd) {
                // Swipe right -> delete
                return true; // allow dismissal
              }
              return false;
            },
            onDismissed: (direction) {
              // Handle deletions with undo
              _deleteItemById(game['id']);
            },
            child: Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: Container(
                  color: (game['selected'] as bool) ? Colors.green[50] : null,
                  child: ListTile(
                    leading: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${index + 1}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            game['image'],
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: 64,
                                height: 64,
                                color: Colors.grey[300],
                                child: const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) => Container(
                              width: 64,
                              height: 64,
                              color: Colors.grey[200],
                              child: const Icon(Icons.videogame_asset, color: Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                    title: Text(game['title']),
                    subtitle: Text(game['subtitle']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: (game['selected'] as bool)
                              ? const Padding(
                                  padding: EdgeInsets.only(right: 8.0),
                                  child: Icon(Icons.check_circle, color: Colors.green, key: ValueKey('sel')),
                                )
                              : const SizedBox(width: 0, key: ValueKey('nosel')),
                        ),
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ),
          );
        }),
                ), // end ReorderableListView
              ), // end RefreshIndicator
            ), // end Expanded
          ],
        ), // end Column
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_games.any((g) => g['selected'] as bool))
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: FloatingActionButton(
                heroTag: 'delete_btn',
                onPressed: _deleteSelected,
                backgroundColor: Colors.red,
                child: const Icon(Icons.delete),
              ),
            ),
          FloatingActionButton(
            heroTag: 'add_btn',
            onPressed: _showAddGameDialog,
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
