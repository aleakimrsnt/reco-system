import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ChatMessage extends StatefulWidget {
  final String sellerUsername;
  final String sellerId;
  final String? chatRoomId;

  ChatMessage({
    required this.sellerUsername,
    required this.sellerId,
    this.chatRoomId,
  });

  @override
  _ChatMessageState createState() => _ChatMessageState();
}

class _ChatMessageState extends State<ChatMessage> {
  final TextEditingController _messageController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();
  String? chatRoomId;
  Map<String, dynamic>? sellerProfile;
  bool _isUploading = false;
  bool _isError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  void _initializeChat() async {
    try {
      if (widget.chatRoomId != null) {
        setState(() {
          chatRoomId = widget.chatRoomId;
        });
        print('Using provided chat room ID: $chatRoomId');
      } else {
        await _initializeChatRoom();
      }
      await _fetchSellerProfile();
    } catch (e) {
      print('Error in _initializeChat: $e');
      setState(() {
        _isError = true;
        _errorMessage = 'Failed to initialize chat: $e';
      });
    }
  }

  String _generateChatRoomId(String senderId, String recipientId) {
    List<String> ids = [senderId, recipientId];
    ids.sort();
    return ids.join('_');
  }

  Future<void> _initializeChatRoom() async {
    try {
      User? currentUser = _auth.currentUser;

      if (currentUser != null) {
        String generatedChatRoomId =
            _generateChatRoomId(currentUser.uid, widget.sellerId);

        print('Generated chat room ID: $generatedChatRoomId');

        try {
          DocumentSnapshot chatRoomSnapshot = await _firestore
              .collection('chats')
              .doc(generatedChatRoomId)
              .get();

          setState(() {
            chatRoomId = generatedChatRoomId;
          });

          print('Chat room exists: ${chatRoomSnapshot.exists}');

          if (!chatRoomSnapshot.exists) {
            await _firestore.collection('chats').doc(generatedChatRoomId).set({
              'participants': [currentUser.uid, widget.sellerId],
              'createdAt': FieldValue.serverTimestamp(),
              'lastMessage': null,
              'lastMessageTime': null,
            });
            print('Created new chat room');
          }
        } catch (e) {
          print('Error getting/creating chat room: $e');
          setState(() {
            _isError = true;
            _errorMessage = 'Error getting/creating chat room: $e';
          });
        }
      } else {
        print('Error: Current user is null');
        setState(() {
          _isError = true;
          _errorMessage = 'You must be logged in to chat';
        });
      }
    } catch (e) {
      print('Error in _initializeChatRoom: $e');
      setState(() {
        _isError = true;
        _errorMessage = 'Failed to initialize chat room: $e';
      });
    }
  }

  Future<void> _fetchSellerProfile() async {
    try {
      DocumentSnapshot sellerSnapshot = await _firestore
          .collection('Users Credentials')
          .doc(widget.sellerId)
          .get();

      if (sellerSnapshot.exists) {
        setState(() {
          sellerProfile = sellerSnapshot.data() as Map<String, dynamic>?;
        });
        print('Seller profile fetched successfully');
      } else {
        print('Seller profile does not exist');
      }
    } catch (e) {
      print('Error fetching seller profile: $e');
    }
  }

  // Function to pick image from gallery or camera
  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Photo Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Function to get image from source and upload it
  Future<void> _getImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 70, // Reduce image quality to save storage
      );

      if (pickedFile != null) {
        setState(() {
          _isUploading = true; // Show loading indicator
        });

        await _uploadImageToFirebase(File(pickedFile.path));

        setState(() {
          _isUploading = false; // Hide loading indicator
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      setState(() {
        _isUploading = false;
        _isError = true;
        _errorMessage = 'Failed to pick image: $e';
      });
    }
  }

  // Function to upload image to Firebase Storage
  Future<void> _uploadImageToFirebase(File imageFile) async {
    User? currentUser = _auth.currentUser;

    if (currentUser != null && chatRoomId != null) {
      try {
        // Create a unique filename
        String fileName =
            'chat_image_${DateTime.now().millisecondsSinceEpoch}.jpg';

        // Reference to the storage location
        Reference storageReference = _storage
            .ref()
            .child('chats_images')
            .child(chatRoomId!)
            .child(fileName);

        // Upload the file
        UploadTask uploadTask = storageReference.putFile(imageFile);

        // Get download URL after upload completes
        TaskSnapshot taskSnapshot = await uploadTask;
        String downloadUrl = await taskSnapshot.ref.getDownloadURL();

        // Send message with image URL
        await _sendImageMessage(downloadUrl);

        print('Image uploaded successfully: $downloadUrl');
      } catch (e) {
        print('Error uploading image: $e');
        setState(() {
          _isError = true;
          _errorMessage = 'Failed to upload image: $e';
        });
      }
    } else {
      print('Error: Current user or chatRoomId is null');
      setState(() {
        _isError = true;
        _errorMessage = 'You must be logged in to send images';
      });
    }
  }

  // Function to send an image message
  Future<void> _sendImageMessage(String imageUrl) async {
    User? currentUser = _auth.currentUser;

    if (currentUser != null && chatRoomId != null) {
      try {
        // Send the image message to Firestore
        await _firestore
            .collection('chats')
            .doc(chatRoomId)
            .collection('messages')
            .add({
          'senderId': currentUser.uid,
          'recipientId': widget.sellerId,
          'text': '', // Empty text for image messages
          'imageUrl': imageUrl, // Add image URL
          'messageType': 'image', // Specify message type
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Update last message in chat document
        await _firestore.collection('chats').doc(chatRoomId).update({
          'lastMessage': '📷 Image',
          'lastMessageTime': FieldValue.serverTimestamp(),
        });

        // Send notification
        DocumentSnapshot recipientDoc = await _firestore
            .collection('Users Credentials')
            .doc(widget.sellerId)
            .get();

        if (recipientDoc.exists && recipientDoc.data() != null) {
          Map<String, dynamic> recipientData =
              recipientDoc.data() as Map<String, dynamic>;
          String? fcmToken = recipientData['fcmToken'];

          if (fcmToken != null && fcmToken.isNotEmpty) {
            await sendChatNotification(
                fcmToken, widget.sellerUsername, '📷 Sent you an image');
          }
        }
      } catch (e) {
        print('Error sending image message: $e');
        setState(() {
          _isError = true;
          _errorMessage = 'Failed to send image message: $e';
        });
      }
    }
  }

  void _sendMessage() async {
    User? currentUser = _auth.currentUser;

    if (currentUser != null &&
        _messageController.text.isNotEmpty &&
        chatRoomId != null) {
      try {
        String messageText = _messageController.text.trim();

        // Send the message to Firestore
        await _firestore
            .collection('chats')
            .doc(chatRoomId)
            .collection('messages')
            .add({
          'senderId': currentUser.uid,
          'recipientId': widget.sellerId,
          'text': messageText,
          'messageType': 'text', // Specify message type
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Update last message in chat document
        await _firestore.collection('chats').doc(chatRoomId).update({
          'lastMessage': messageText,
          'lastMessageTime': FieldValue.serverTimestamp(),
        });

        _messageController.clear();

        // Fetch recipient's FCM token
        DocumentSnapshot recipientDoc = await _firestore
            .collection('Users Credentials')
            .doc(widget.sellerId)
            .get();

        if (recipientDoc.exists && recipientDoc.data() != null) {
          Map<String, dynamic> recipientData =
              recipientDoc.data() as Map<String, dynamic>;
          String? fcmToken = recipientData['fcmToken'];

          if (fcmToken != null && fcmToken.isNotEmpty) {
            await sendChatNotification(
                fcmToken, widget.sellerUsername, messageText);
          } else {
            print("❌ No FCM Token found for this recipient");
          }
        }
      } catch (e) {
        print('Error sending message: $e');
        setState(() {
          _isError = true;
          _errorMessage = 'Failed to send message: $e';
        });
      }
    }
  }

  Future<String?> getAccessTokenFromFirestore() async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('tokens')
          .doc('accessToken')
          .get();

      if (snapshot.exists) {
        return snapshot['token'];
      } else {
        print("No access token found in Firestore.");
        return null;
      }
    } catch (e) {
      print("Error fetching access token: $e");
      return null;
    }
  }

  Future<void> sendChatNotification(
      String fcmToken, String sellerUsername, String message) async {
    try {
      String? token = await getAccessTokenFromFirestore();
      User? currentUser = FirebaseAuth.instance.currentUser;

      if (token == null) {
        print("Error: No valid access token available.");
        return;
      }

      var messagePayload = {
        'message': {
          'token': fcmToken,
          'notification': {
            'title': "New message from $sellerUsername",
            'body': message,
          },
          'data': {
            'type': "chat",
            'senderId': currentUser?.uid,
            'senderUsername': sellerUsername,
            'chatRoomId': chatRoomId
          },
        }
      };

      final url =
          'https://fcm.googleapis.com/v1/projects/reco-system-83654/messages:send';
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(messagePayload),
      );

      if (response.statusCode == 200) {
        print("Notification sent successfully!");
      } else {
        print("Error sending notification: ${response.body}");
      }
    } catch (e) {
      print("Error sending notification: $e");
    }
  }

  // Function to build message bubble based on message type
  Widget _buildMessageBubble(
      DocumentSnapshot message, bool isMe, String formattedTime) {
    try {
      final messageData = message.data() as Map<String, dynamic>?;
      if (messageData == null) {
        print('Error: Message data is null');
        return SizedBox.shrink();
      }

      String? messageType = messageData['messageType'] ?? 'text';
      print('Message type: $messageType'); // Debug print

      // For text messages
      if (messageType == 'text') {
        final text = messageData['text'] ?? 'No text';
        return Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: isMe ? Colors.black : Colors.grey[300],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                  bottomLeft: isMe ? Radius.circular(15) : Radius.circular(0),
                  bottomRight: isMe ? Radius.circular(0) : Radius.circular(15),
                ),
              ),
              child: Text(
                text,
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    fontSize: 15,
                    color: isMe ? Colors.white : Colors.black,
                  ),
                ),
              ),
            ),
            SizedBox(height: 5),
            Text(
              formattedTime,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        );
      }
      // For image messages
      else if (messageType == 'image') {
        final imageUrl = messageData['imageUrl'];
        if (imageUrl == null || imageUrl.isEmpty) {
          print('Error: Image URL is null or empty');
          return SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width *
                    0.6, // Max width 60% of screen
                maxHeight: 200, // Max height
              ),
              padding: EdgeInsets.all(3.0),
              decoration: BoxDecoration(
                color: isMe ? Colors.black : Colors.grey[300],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                  bottomLeft: isMe ? Radius.circular(15) : Radius.circular(0),
                  bottomRight: isMe ? Radius.circular(0) : Radius.circular(15),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: GestureDetector(
                  onTap: () {
                    // Show full image when tapped
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          backgroundColor: Colors.black,
                          appBar: AppBar(
                            backgroundColor: Colors.black,
                            iconTheme: IconThemeData(color: Colors.white),
                          ),
                          body: Center(
                            child: InteractiveViewer(
                              panEnabled: true,
                              boundaryMargin: EdgeInsets.all(20),
                              minScale: 0.5,
                              maxScale: 4,
                              child: Image.network(
                                imageUrl,
                                fit: BoxFit.contain,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          lightColorScheme.primary),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  print('Error loading full image: $error');
                                  return Container(
                                    color: Colors.grey[300],
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 60,
                                      color: Colors.red,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 200,
                        height: 150,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                lightColorScheme.primary),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print('Error loading thumbnail image: $error');
                      return Container(
                        width: 200,
                        height: 150,
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.broken_image,
                          size: 60,
                          color: Colors.red,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            SizedBox(height: 5),
            Text(
              formattedTime,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        );
      }
      // Default fallback
      return SizedBox.shrink();
    } catch (e) {
      print('Error rendering message bubble: $e');
      return SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    User? currentUser = _auth.currentUser;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(90.0),
        child: Container(
          decoration: BoxDecoration(
            color: lightColorScheme.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(33),
              bottomRight: Radius.circular(33),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (sellerProfile != null) ...[
                    CircleAvatar(
                      radius: 20,
                      backgroundColor:
                          sellerProfile!['profile_picture'] != null &&
                                  sellerProfile!['profile_picture'] != ''
                              ? Colors.transparent
                              : sellerProfile!.containsKey('profile_color')
                                  ? Color(sellerProfile!['profile_color'])
                                  : Colors.grey,
                      backgroundImage:
                          sellerProfile!['profile_picture'] != null &&
                                  sellerProfile!['profile_picture'] != ''
                              ? NetworkImage(sellerProfile!['profile_picture'])
                              : null,
                      child: sellerProfile!['profile_picture'] == null ||
                              sellerProfile!['profile_picture'] == ''
                          ? Text(
                              sellerProfile!.containsKey('profile_initial')
                                  ? sellerProfile!['profile_initial']
                                  : widget.sellerUsername.isNotEmpty
                                      ? widget.sellerUsername[0].toUpperCase()
                                      : '?',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    SizedBox(width: 10),
                  ],
                  Text(
                    widget.sellerUsername,
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 20.0),
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            centerTitle: true,
            elevation: 0,
          ),
        ),
      ),
      body: _isError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline,
                      color: Colors.orange, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Something went wrong',
                    style: GoogleFonts.urbanist(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      "We couldn’t load the chat. Please check your internet connection or try again.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isError = false;
                        _errorMessage = '';
                      });
                      _initializeChat();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lightColorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: Icon(Icons.refresh, color: Colors.white),
                    label: Text(
                      "Try Again",
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : chatRoomId == null
              ? Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(lightColorScheme.primary),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _firestore
                            .collection('chats')
                            .doc(chatRoomId)
                            .collection('messages')
                            .orderBy('createdAt', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            print('Error in StreamBuilder: ${snapshot.error}');
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.error_outline,
                                      color: Colors.red, size: 48),
                                  SizedBox(height: 16),
                                  Text(
                                    'Error loading messages',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    '${snapshot.error}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.red[700]),
                                  ),
                                ],
                              ),
                            );
                          }

                          if (!snapshot.hasData) {
                            return Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    lightColorScheme.primary),
                              ),
                            );
                          }

                          var messages = snapshot.data!.docs;

                          if (messages.isEmpty) {
                            return Center(
                              child: Text(
                                'No messages yet. Start the conversation!',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            );
                          }

                          return ListView.builder(
                            reverse: true,
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              try {
                                var message = messages[index];
                                var messageData =
                                    message.data() as Map<String, dynamic>?;

                                if (messageData == null) {
                                  print(
                                      'Error: Message data at index $index is null');
                                  return SizedBox.shrink();
                                }

                                if (!messageData.containsKey('senderId')) {
                                  print(
                                      'Error: senderId is missing for message at index $index');
                                  return SizedBox.shrink();
                                }

                                bool isMe =
                                    messageData['senderId'] == currentUser!.uid;

                                Timestamp? createdAt =
                                    messageData['createdAt'] as Timestamp?;
                                DateTime messageTime =
                                    createdAt?.toDate() ?? DateTime.now();
                                String formattedTime =
                                    DateFormat('HH:mm').format(messageTime);

                                return Align(
                                  alignment: isMe
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 5.0,
                                      horizontal: 20.0,
                                    ),
                                    child: _buildMessageBubble(
                                        message, isMe, formattedTime),
                                  ),
                                );
                              } catch (e) {
                                print(
                                    'Error rendering message at index $index: $e');
                                return SizedBox.shrink();
                              }
                            },
                          );
                        },
                      ),
                    ),
                    // Show loading indicator while uploading
                    if (_isUploading)
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    lightColorScheme.primary),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Uploading image...",
                              style: TextStyle(
                                color: lightColorScheme.primary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(
                          bottom: 20.0, left: 10.0, right: 10.0),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.add_a_photo,
                                color: lightColorScheme.primary),
                            onPressed: _pickImage,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              style: GoogleFonts.urbanist(
                                textStyle: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                              ),
                              decoration: InputDecoration(
                                hintText: "Type your message...",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20.0),
                                  borderSide: BorderSide(
                                    color: lightColorScheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20.0),
                                  borderSide: BorderSide(
                                    color: Colors.grey,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20.0),
                                  borderSide: BorderSide(
                                    color: lightColorScheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 10.0, horizontal: 15.0),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.send,
                                color: lightColorScheme.primary),
                            onPressed: _sendMessage,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
