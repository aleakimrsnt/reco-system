import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:uuid/uuid.dart';
import 'user_product_details.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

class AddProductScreen extends StatefulWidget {
  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _quantityController =
      TextEditingController(); // Add quantity controller
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Add classTags field
  String _selectedClassTags = 'CDs';

  // Categories mapping (code value to display value)
  final Map<String, String> _categories = {
    'Select': 'Select', // Add this line
    'CDs': 'CDs',
    'egg-tray': 'Egg Tray',
    'glass-bottles': 'Glass Bottles',
    'metal-cans': 'Metal Cans',
    'paper-plates': 'Paper Plates',
    'pet-bottles': 'PET Bottles',
    'plastic-and-paper-cups': 'Plastic and Paper Cups',
    'plastic-bags': 'Plastic Bags',
    'plastic-fork': 'Plastic Fork',
    'plastic-jar': 'Plastic Jar',
    'plastic-spoon': 'Plastic Spoon',
    'plastic-straws': 'Plastic Straws',
    'tissue-core': 'Tissue Core',
    'torn-papers': 'Torn Papers',
    'used-boxes': 'Used Boxes',
    'whole-papers': 'Whole Papers',
  };

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(File image) async {
    try {
      String fileName = const Uuid().v1();
      Reference storageRef =
          FirebaseStorage.instance.ref().child('products/$fileName');
      UploadTask uploadTask = storageRef.putFile(image);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print("Error uploading image: $e");
      return null;
    }
  }

  Future<void> _addProduct() async {
    String name = _nameController.text.trim();
    String description = _descriptionController.text.trim();
    String price = _priceController.text.trim();
    String quantity = _quantityController.text.trim(); // Get quantity value

    // Validate all fields including quantity
    if (name.isEmpty ||
        description.isEmpty ||
        price.isEmpty ||
        quantity.isEmpty ||
        _image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
          LocalizationService.translate('fill_all_fields'),
        )),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
          LocalizationService.translate('user_not_logged_in'),
        )),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    String? imageUrl = await _uploadImage(_image!);

    if (imageUrl != null) {
      try {
        DocumentReference productRef =
            await FirebaseFirestore.instance.collection('Products').add({
          'name': name,
          'description': description,
          'price': double.parse(price),
          'quantity': int.parse(quantity), // Add quantity to Firestore
          'image': imageUrl,
          'classTags': _selectedClassTags,
          'markedAs': 'For Sale',
          'createdAt': Timestamp.now(),
          'userId': user.uid,
          'soldTo': 'Search User'
        });

        _audioPlayer.play(AssetSource("sounds/error.mp3"));
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              LocalizationService.translate('success'),
            ),
            content: Text(
              LocalizationService.translate('product_added'),
              style: GoogleFonts.urbanist(
                textStyle: const TextStyle(fontSize: 16, color: Colors.black),
              ),
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserProductDetailsScreen(
                        productId: productRef.id,
                        name: name,
                        description: description,
                        markedAs: 'For Sale',
                        price: double.parse(price),
                        imageUrl: imageUrl,
                        classTags: _selectedClassTags,
                        createdAt: DateTime.now(),
                        soldTo: 'Search User',
                      ),
                    ),
                  );
                },
                child: Text(
                  LocalizationService.translate('view_product'),
                ),
              ),
            ],
          ),
        );

        _nameController.clear();
        _descriptionController.clear();
        _priceController.clear();
        _quantityController.clear(); // Clear quantity controller
        setState(() {
          _image = null;
          _selectedClassTags = 'CDs'; // Reset classTags to default
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding project: $e')),
        );
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Hide the keyboard on tap outside
      },
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(85.0), // Set the custom height
          child: Container(
            decoration: BoxDecoration(
              color: lightColorScheme.primary, // AppBar background color
              borderRadius: BorderRadius.only(
                bottomLeft:
                    Radius.circular(33), // Adjust for bottom left corner radius
                bottomRight: Radius.circular(
                    33), // Adjust for bottom right corner radius
              ),
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              title: Padding(
                padding:
                    const EdgeInsets.only(top: 25.0), // Adjust this padding
                child: Text(
                  LocalizationService.translate('sell_your_product'),
                  style: GoogleFonts.urbanist(
                      textStyle: TextStyle(
                    color: Colors.white,
                  )),
                ),
              ),
              leading: IconButton(
                padding: const EdgeInsets.only(top: 25.0),
                icon: Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              centerTitle: true,
              elevation: 0, // Remove shadow for a flat look
            ),
          ),
        ),
        body: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(lightColorScheme.primary),
              ))
            : SingleChildScrollView(
                // Wrap everything in SingleChildScrollView
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40.0, vertical: 35.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 0.0), // Adjust the top padding value
                        child: Text(
                          LocalizationService.translate('turn_creations'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.italic,
                              fontSize: 15,
                              color: Color.fromARGB(255, 7, 3, 3),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 1,
                              blurRadius: 4, // The blur effect of the shadow
                              offset: Offset(
                                  0, 3), // The offset of the shadow (x, y)
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: _image == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_a_photo, size: 40),
                                      SizedBox(height: 10),
                                      Text(
                                        LocalizationService.translate(
                                            'add_photos'),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 16,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  )
                                : Image.file(_image!, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                      SizedBox(height: 25),
                      Column(
                        children: [
                          _buildTextField('Title', _nameController,
                              maxLength: 30),
                          SizedBox(height: 25),
                          _buildTextField('Description', _descriptionController,
                              maxLines: 3, maxLength: 40),
                          SizedBox(height: 25),
                          _buildTextField('Price', _priceController,
                              keyboardType: TextInputType.number,
                              maxLength: 100),
                          SizedBox(height: 25),
                          _buildTextField('Quantity',
                              _quantityController, // Add quantity field
                              keyboardType: TextInputType.number,
                              maxLength: 10),
                          SizedBox(height: 25),
                          _buildClassTagsDropdown(), // Add the dropdown field
                        ],
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _addProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lightColorScheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: Text(
                          LocalizationService.translate('sell'),
                          style: GoogleFonts.urbanist(
                            textStyle: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // Helper method to create a text field with consistent styling
  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 1,
            blurRadius: 4, // The blur effect of the shadow
            offset: Offset(0, 3), // The offset of the shadow (x, y)
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.urbanist(
            fontSize: 15,
            color: Colors.black,
          ),
          filled: true,
          fillColor: Colors.grey[300],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.all(16),
        ),
        textAlignVertical:
            maxLines > 1 ? TextAlignVertical.top : TextAlignVertical.center,
      ),
    );
  }

  // Helper method to create the classTags dropdown
  Widget _buildClassTagsDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: DropdownButtonFormField<String>(
          value: _selectedClassTags,
          decoration: InputDecoration(
            labelText: 'Select Recyclable Material',
            labelStyle: GoogleFonts.urbanist(
              fontSize: 15,
              color: Colors.black,
            ),
            filled: true,
            fillColor: Colors.grey[300],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.all(16),
          ),
          style: GoogleFonts.urbanist(
            fontSize: 15,
            color: Colors.black,
          ),
          dropdownColor: Colors.grey[200],
          borderRadius: BorderRadius.circular(18),
          items: _categories.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedClassTags = value!;
            });
          },
        ),
      ),
    );
  }
}
