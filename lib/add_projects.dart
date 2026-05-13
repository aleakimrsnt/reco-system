import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProjectScreen extends StatefulWidget {
  @override
  _AddProjectScreenState createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text input fields
  final TextEditingController _documentIdController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _materialsController = TextEditingController();
  final TextEditingController _stepsTitleController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _demoController = TextEditingController();
  final TextEditingController _tipsController = TextEditingController();

  // Selected values for dropdown fields
  String? _selectedCategory;
  String? _selectedTag;

  // List of available categories
  final List<String> _categories = [
    'pet-bottles',
    'plastic-cutlery',
    'plastic-bags',
    'plastic-straws',
    'cds',
    'glass-bottles',
    'jars',
    'metal-cans',
    'papers',
    'cups',
    'paper-plates',
    'cardboard',
  ];

  // List of available tags
  final List<String> _tags = [
    'pet-bottle-base',
    'pet-bottle-cap',
    'pet-bottle-neck',
    'plastic-spoon-bowl',
    'plastic-fork-tines',
    'plastic-cutlery-handle',
    'plastic-bag-handle',
    'plastic-bag-base',
    'glass-bottle-lid',
    'glass-bottle-body',
    'jar-lid',
    'jar-body',
    'metal-cans',
    'plastic-straws',
    'cds',
    'torn-papers',
    'whole-papers',
    'magazines',
    'cups',
    'paper-plates',
    'used-boxes',
    'tissue-core',
    'egg-tray',
  ];

  // Function to submit data to Firestore
  Future<void> _submitData() async {
    if (_formKey.currentState!.validate()) {
      String documentId = _documentIdController.text.trim();
      List<String> materials = _materialsController.text.split(' + ');
      List<String> steps = _stepsController.text.split(' + ');
      List<String> stepsTitle = _stepsTitleController.text.split(' + ');
      List<String> demo = _demoController.text.split(' + ');

      await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(documentId)
          .set({
        'name': _nameController.text.trim(),
        'category': _selectedCategory ?? '',
        'desc': _descController.text.trim(),
        'image': _imageController.text.trim(),
        'materials': materials,
        'steps': steps,
        'stepsTitle': stepsTitle,
        'demo': demo,
        'tags': _selectedTag ?? '',
        'tips': _tipsController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Project added successfully!'),
      ));

      // Clear the form after submission
      _formKey.currentState!.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add DIY Project'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _documentIdController,
                decoration: InputDecoration(labelText: 'Document ID'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a document ID';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a project name';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(labelText: 'Category'),
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(labelText: 'Description'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _imageController,
                decoration: InputDecoration(labelText: 'Image URL'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an image URL';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _materialsController,
                decoration:
                    InputDecoration(labelText: 'Materials (' + '-separated)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter materials';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _stepsController,
                decoration:
                    InputDecoration(labelText: 'Steps (' + '-separated)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter steps';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _stepsTitleController,
                decoration:
                    InputDecoration(labelText: 'Steps Title (' + '-separated)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter steps titles';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _demoController,
                decoration:
                    InputDecoration(labelText: 'Demo URLs (' + '-separated)'),
              ),
              DropdownButtonFormField<String>(
                value: _selectedTag,
                decoration: InputDecoration(labelText: 'Tags'),
                items: _tags.map((tag) {
                  return DropdownMenuItem<String>(
                    value: tag,
                    child: Text(tag),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedTag = newValue;
                  });
                },
              ),
              TextFormField(
                controller: _tipsController,
                decoration: InputDecoration(labelText: 'Tips'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitData,
                child: Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
