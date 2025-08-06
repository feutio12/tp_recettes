import 'package:flutter/material.dart';
import 'package:tp_recettes_sqflite/models/recipe.dart';
import 'DataBase/DatabaseHelper.dart';
import 'componements/Recipe_card.dart';

class Integration extends StatefulWidget {
  const Integration({super.key});

  @override
  State<Integration> createState() => _RecipeAppState();
}

class _RecipeAppState extends State<Integration> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<Recipe> _recipes = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final recipes = await DatabaseHelper().getAll();
    setState(() => _recipes.addAll(recipes));
  }

  Future<void> _addRecipe() async {
    final t = _titleController.text.trim();
    final d = _descriptionController.text.trim();

    if (t.isEmpty || d.isEmpty) return;

    final recipe = Recipe(title: t, description: d);
    final id = await DatabaseHelper().insert(recipe);

    setState(() {
      _recipes.add(Recipe(id: id, title: t, description: d));
      _titleController.clear();
      _descriptionController.clear();
      _currentIndex = 0; // Retour à la liste après ajout
    });
  }

  Future<void> _deleteRecipe(Recipe recipe) async {
    if (recipe.id != null) {
      await DatabaseHelper().delete(recipe.id!);
    }
    setState(() => _recipes.remove(recipe));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Recettes'),
        centerTitle: true,
      ),
      body: _currentIndex == 0 ? _buildListScreen() : _buildAddScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Liste',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Ajouter',
          ),
        ],
      ),
    );
  }

  Widget _buildListScreen() {
    return RefreshIndicator(
      onRefresh: _loadRecipes,
      child: _recipes.isEmpty
          ? const Center(
        child: Text(
          'Aucune recette disponible\nCommencez par en ajouter une !',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: _recipes.length,
        itemBuilder: (context, index) {
          final recipe = _recipes[index];
          return RecipeCard(
            recipe: recipe,
            onDelete: () => _deleteRecipe(recipe),
          );
        },
      ),
    );
  }

  Widget _buildAddScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Titre de la recette',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _addRecipe,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('Enregistrer la recette'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}