import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/chat/chat_message.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:audioplayers/audioplayers.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  _InboxScreenState createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, dynamic> _userCache = {}; // Cache to store user data
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _refreshChatRooms() async {
    setState(() {}); // Trigger a rebuild to refresh data
    await Future.delayed(
        const Duration(milliseconds: 500)); // Optional delay for effect
  }

  // Stream to fetch chat rooms in real-time
  Stream<List<Map<String, dynamic>>> _getChatRoomsStream() {
    User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUser.uid)
        .snapshots()
        .asyncMap((chatRoomsSnapshot) async {
      List<Map<String, dynamic>> chatList = [];
      for (var chatRoom in chatRoomsSnapshot.docs) {
        var chatRoomId = chatRoom.id;

        // Get the latest message in the 'messages' subcollection
        var lastMessageSnapshot = await _firestore
            .collection('chats')
            .doc(chatRoomId)
            .collection('messages')
            .orderBy('createdAt', descending: true)
            .limit(1)
            .get();

        if (lastMessageSnapshot.docs.isNotEmpty) {
          var lastMessage = lastMessageSnapshot.docs.first;
          String recipientId = lastMessage['recipientId'];
          String senderId = lastMessage['senderId'];

          // Determine the other user in the chat
          String otherUserId =
              currentUser.uid == senderId ? recipientId : senderId;

          // Fetch recipient data if not cached
          Map<String, dynamic> recipientData = _userCache[otherUserId] ?? {};
          if (recipientData.isEmpty) {
            DocumentSnapshot recipientSnapshot = await _firestore
                .collection('Users Credentials')
                .doc(otherUserId)
                .get();

            if (recipientSnapshot.exists) {
              final data = recipientSnapshot.data() as Map<String, dynamic>?;

              recipientData = {
                'username': data?['username'] ?? 'Unknown User',
                'profile_picture': data?.containsKey('profile_picture') == true
                    ? data!['profile_picture']
                    : '', // Default to empty if field missing
                'profile_initial': data?.containsKey('profile_initial') == true
                    ? data!['profile_initial']
                    : '?', // Default to '?' if field missing
                'profile_color': data?.containsKey('profile_color') == true
                    ? data!['profile_color']
                    : 0xFF808080, // Default to grey if field missing
              };
              _userCache[otherUserId] = recipientData; // Cache the data
            } else {
              recipientData = {
                'username': 'Unknown User',
                'profile_pic': '',
                'profile_initial': '?',
                'profile_color': 0xFF808080, // Default to grey
              };
            }
          }

          // Add chat room data to list
          chatList.add({
            'recipientId': otherUserId,
            'recipientUsername': recipientData['username'],
            'profile_pic': recipientData['profile_picture'],
            'profile_initial': recipientData['profile_initial'],
            'profile_color': recipientData['profile_color'],
            'lastMessage': lastMessage['text'],
            'createdAt': lastMessage['createdAt'],
            'chatRoomId': chatRoomId,
          });
        }
      }
      return chatList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(85.0),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(33),
              bottomRight: Radius.circular(33),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0),
              child: Text(
                'Your messages',
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.of(context).pop(),
            ),
            centerTitle: true,
            elevation: 0,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshChatRooms,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Search bar
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: lightColorScheme.primary),
                  borderRadius: BorderRadius.circular(30.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: lightColorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Search',
                            hintStyle: GoogleFonts.urbanist(
                              textStyle: const TextStyle(
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // StreamBuilder to display the chat rooms in real-time
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _getChatRoomsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                          child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            lightColorScheme.primary),
                      ));
                    }
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Unable to load messages.\nPlease check your internet connection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red),
                        ),
                      );
                    }

                    List<Map<String, dynamic>> chatRooms = snapshot.data ?? [];

                    if (chatRooms.isEmpty) {
                      return const Center(child: Text('No messages found.'));
                    }

                    return ListView.builder(
                      itemCount: chatRooms.length,
                      itemBuilder: (context, index) {
                        var chatRoom = chatRooms[index];
                        String lastMessage = chatRoom['lastMessage'];
                        String recipientUsername =
                            chatRoom['recipientUsername'];
                        DateTime? messageTime;
                        if (chatRoom['createdAt'] is Timestamp) {
                          messageTime =
                              (chatRoom['createdAt'] as Timestamp).toDate();
                        } else {
                          messageTime = null; // fallback if null or invalid
                        }

                        String? profilePic = chatRoom['profile_pic'];
                        String profileInitial = chatRoom['profile_initial'];
                        int profileColor = chatRoom['profile_color'];

                        return Dismissible(
                          key: Key(chatRoom['recipientId']),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            color: Colors.red,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child:
                                const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (context) {
                                _audioPlayer
                                    .play(AssetSource("sounds/error.mp3"));
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  title: Text(
                                    "Confirm Deletion",
                                    style: GoogleFonts.urbanist(
                                      textStyle: const TextStyle(
                                          fontSize: 23,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  content: Text(
                                    "Are you sure you want to delete the chat with $recipientUsername?",
                                    style: GoogleFonts.urbanist(
                                      textStyle: const TextStyle(
                                          fontSize: 16, color: Colors.black),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text("Cancel"),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text("Delete"),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          onDismissed: (direction) async {
                            await _firestore
                                .collection('chats')
                                .doc(chatRoom['chatRoomId'])
                                .delete();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Chat with $recipientUsername deleted')),
                            );
                          },
                          child: ListTile(
                            leading: (profilePic != null &&
                                    profilePic.isNotEmpty)
                                ? CircleAvatar(
                                    radius: 30,
                                    backgroundImage: NetworkImage(profilePic),
                                  )
                                : CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Color(profileColor),
                                    child: Text(
                                      profileInitial,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                            title: Text(
                              recipientUsername,
                              style: GoogleFonts.urbanist(
                                textStyle: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            subtitle: Text(
                              lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  messageTime != null
                                      ? '${messageTime.hour}:${messageTime.minute.toString().padLeft(2, '0')}'
                                      : 'No Time', // 👈 fallback label
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 5),
                                const Icon(Icons.circle,
                                    color: Colors.blue, size: 15),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatMessage(
                                    sellerUsername: recipientUsername,
                                    sellerId: chatRoom['recipientId'],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
