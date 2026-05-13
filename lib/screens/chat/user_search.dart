import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reco_system/theme/theme.dart';

class UserSearchScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search Users'),
      ),
      body: UserSearchBody(),
    );
  }
}

class UserSearchBody extends StatefulWidget {
  @override
  _UserSearchBodyState createState() => _UserSearchBodyState();
}

class _UserSearchBodyState extends State<UserSearchBody> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              labelText: 'Search Users',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Users Credentials')
                .where('username', isGreaterThanOrEqualTo: _searchQuery)
                .where('username',
                    isLessThan: _searchQuery + 'z') // Adjust for query range
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                    child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(lightColorScheme.primary),
                ));
              }

              final users = snapshot.data!.docs;

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    title: Text(user['username'] ?? 'No Username'),
                    onTap: () {
                      // Handle user selection
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
