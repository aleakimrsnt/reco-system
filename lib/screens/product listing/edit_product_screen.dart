import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class EditProductScreen extends StatefulWidget {
  final String productId;
  final String name;
  final String description;
  final String markedAs;
  final dynamic price;
  final String imageUrl;
  final String classTags; // Added classTags parameter
  final dynamic createdAt;
  final String soldTo;
  final DateTime soldDate;

  EditProductScreen({
    required this.productId,
    required this.name,
    required this.description,
    required this.markedAs,
    required this.price,
    required this.imageUrl,
    required this.classTags, // Added classTags parameter
    required this.createdAt,
    required this.soldTo,
    required this.soldDate,
  });

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _soldToController;
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  late String _imageUrl;
  String? _markedAs;
  String? _selectedUsername; // Selected username
  DateTime? _soldDate;

  // Add selected class tags variable
  late String _selectedClassTags;

  // Categories mapping (code value to display value)
  final Map<String, String> _categories = {
    'Select Tags': 'Select Tags',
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

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _descriptionController = TextEditingController(text: widget.description);
    _priceController = TextEditingController(text: widget.price.toString());
    _soldToController = TextEditingController(text: widget.soldTo);
    _imageUrl = widget.imageUrl;
    _markedAs = widget.markedAs;
    _selectedClassTags = widget.classTags; // Initialize selected class tags
    _fetchUsernames();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _soldToController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsernames() async {
    try {
      // Fetch all users
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('Users Credentials')
          .get();

      // Extract unique usernames
      final uniqueUsernames = <String>{};
      usersSnapshot.docs.forEach((doc) {
        final username = doc.data()['username'] as String?;
        if (username != null && username.isNotEmpty) {
          uniqueUsernames.add(username);
        }
      });

      setState(() {});
    } catch (e) {
      print('Error fetching usernames: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
          LocalizationService.translate('error_loading_users'),
        )),
      );
    }
  }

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
      String fileName =
          widget.productId; // Use the product ID for the image name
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

  Future<void> _updateProduct() async {
    String name = _nameController.text.trim();
    String description = _descriptionController.text.trim();
    String price = _priceController.text.trim();

    if (name.isEmpty ||
        description.isEmpty ||
        price.isEmpty ||
        _markedAs == null) {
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

    try {
      String? imageUrl = _imageUrl;

      if (_image != null) {
        imageUrl = await _uploadImage(_image!);
      }

      await FirebaseFirestore.instance
          .collection('Products')
          .doc(widget.productId)
          .update({
        'name': name,
        'description': description,
        'price': double.parse(price),
        'image': imageUrl,
        'classTags': _selectedClassTags, // Add classTags to the update
        'markedAs': _markedAs, // Add markedAs field to update
        'updatedAt': Timestamp.now(),
        'soldTo': _selectedUsername, // Use the selected username
        'soldDate': _soldDate != null ? Timestamp.fromDate(_soldDate!) : null,
      });

      // Close the edit screen and refresh UserProductDetailsScreen
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
          LocalizationService.translate('product_updated'),
        )),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating product: $e')),
      );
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
                  LocalizationService.translate('update_your_product'),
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
                          LocalizationService.translate('update_masterpiece'),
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
                                ? _imageUrl.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(18),
                                        child: Image.network(
                                          _imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.add_a_photo,
                                                    size: 40),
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
                                            );
                                          },
                                        ),
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child:
                                        Image.file(_image!, fit: BoxFit.cover),
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(height: 25),
                      Column(
                        children: [
                          _buildTextField(
                              LocalizationService.translate('title'),
                              _nameController,
                              maxLength: 30),
                          SizedBox(height: 25),
                          _buildTextField(
                              LocalizationService.translate('description'),
                              _descriptionController,
                              maxLines: 3,
                              maxLength: 40),
                          SizedBox(height: 25),
                          _buildTextField(
                              LocalizationService.translate('price'),
                              _priceController,
                              keyboardType: TextInputType.number,
                              maxLength: 100),
                          SizedBox(height: 25),
                          _buildClassTagsDropdown(), // Add the class tags dropdown
                        ],
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _updateProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lightColorScheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: Text(
                          LocalizationService.translate('update'),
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
            labelText: 'Select Class',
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
