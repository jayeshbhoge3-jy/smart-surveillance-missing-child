import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:safe_kids/util.dart';
import '../../../constants.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({Key? key}) : super(key: key);

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<dynamic> users = [];
  bool isLoading = true;
  
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      // .setKey('standard_b17c27a604ffe243acbedf2e687de73756d44b820d95875f20477bbf30bad11a4bd436d9de5aad8fd0f76b38205ce012ebba608d1b511250c2d6dafd67a6406d1217701cd62d6e9fd9f92fc1f5359fec06ebaac517d69cf6cd4f41cef497820a184ef8b58b6d6f6921ec9d1ca4300c644d92e7ce690c935208a8b3af00d50511')
      .setProject("67af79690014346058a3")
      .setSelfSigned(status: true);

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      setState(() => isLoading = true);
      
      final databases = Databases(client);
      final response = await databases.listDocuments(
        databaseId: '67af7bef0029022fab8e',
        collectionId: '67af7bfd0037044e42ef',
      );

      setState(() {
        users = response.documents;
        isLoading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching users: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> deleteUser(String documentId) async {
    try {
      // First get the user document to get their Appwrite User ID
      final databases = Databases(client);
      final userDoc = await databases.getDocument(
        databaseId: '67af7bef0029022fab8e',
        collectionId: '67af7bfd0037044e42ef',
        documentId: documentId,
      );

      // Delete from database
      await databases.deleteDocument(
        databaseId: '67af7bef0029022fab8e',
        collectionId: '67af7bfd0037044e42ef',
        documentId: documentId,
      );

      // Delete from Appwrite Auth
      final users = Account(client);
      await users.deleteIdentity(identityId: documentId);
      // await users.delete(userId: documentId);
      
      await fetchUsers(); // Refresh the list
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting user: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryLightColor,
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
          children: [
            // Title Bar Container
            Container(width: double.infinity, height: 100, margin: EdgeInsets.symmetric(horizontal: 20), color: kPrimaryLightColor,
              child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Enrolled Users", style: textStyle_DM30W500(),),
                ],
              ),
            ),

            // Users Table
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Mobile')),
                      DataColumn(label: Text('Address')),
                      DataColumn(label: Text('User ID')),
                      DataColumn(label: Text('Pan Card')),
                      // DataColumn(label: Text('Actions')),
                    ],
                    rows: users.map<DataRow>((user) {
                      final data = user.data;
                      return DataRow(
                        cells: [
                          DataCell(Text(data['name'] ?? 'N/A')),
                          DataCell(Text(data['email'] ?? 'N/A')),
                          DataCell(Text(data['mobile'] ?? 'N/A')),
                          DataCell(Text(data['address'] ?? 'N/A')),
                          DataCell(Text(data['userID'] ?? 'N/A')),
                          DataCell(
                            data['panCard'] != null
                              ? TextButton(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return Dialog(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AppBar(
                                                backgroundColor: kPrimaryColor,
                                                title: Text('Pan Card', style: textStyle_DM14White(),),
                                                leading: IconButton(
                                                  icon: const Icon(Icons.close, color: Colors.white,),
                                                  onPressed: () => Navigator.pop(context),
                                                ),
                                              ),
                                              Container(
                                                constraints: BoxConstraints(
                                                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                                                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                                                ),
                                                child: Image.network(
                                                  data['panCard'],
                                                  fit: BoxFit.contain,
                                                  loadingBuilder: (context, child, loadingProgress) {
                                                    if (loadingProgress == null) return child;
                                                    return Center(
                                                      child: CircularProgressIndicator(
                                                        value: loadingProgress.expectedTotalBytes != null
                                                            ? loadingProgress.cumulativeBytesLoaded / 
                                                              loadingProgress.expectedTotalBytes!
                                                            : null,
                                                      ),
                                                    );
                                                  },
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return const Center(
                                                      child: Text('Error loading image'),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: const Text("View Pan Card"),
                                )
                              : const Text('N/A')
                          ),
                          // DataCell(
                          //   IconButton(
                          //     icon: const Icon(Icons.delete, color: Colors.red),
                          //     onPressed: () => deleteUser(user.$id),
                          //   ),
                          // ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
    );
  }
}