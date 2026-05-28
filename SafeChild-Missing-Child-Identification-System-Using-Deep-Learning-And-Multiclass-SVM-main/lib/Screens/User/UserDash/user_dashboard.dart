import 'package:appwrite/appwrite.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:safe_kids/constants.dart';
import 'package:safe_kids/util.dart';
import '../../../services/auth_service.dart';
import 'components/grid_card.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({Key? key}) : super(key: key);

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {

  List<dynamic> userRequests = [];
  bool isLoading = true;
  final authService = AuthService();
  Client client = Client()
      .setEndpoint("https://cloud.appwrite.io/v1")
      .setProject("67af79690014346058a3")
      .setSelfSigned(status: true);
  XFile? _selectedImage;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchUserRequests();
  }

  Future<void> fetchUserRequests() async {
    try {
      final userId = await authService.getCurrentUserId();
      print("UserId ${userId.toString()}");
      if (userId == null) {
        throw Exception('User not logged in');
      }
      final databases = Databases(client);  // Make sure client is properly initialized
      final document = await databases.getDocument(
        databaseId: '67af7bef0029022fab8e',
        collectionId: '67af7bfd0037044e42ef',
        documentId: userId,
      );

      setState(() {
        userRequests = document.data['userRequests'];
        // print("userRequests: ${document.data['userRequests']}");
        isLoading = false;
      });
    } catch (e) {
      print("Error $e");
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching requests: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await authService.logout();

      if (!context.mounted) return;
      // Navigate to welcome screen and remove all previous routes
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/',
        (route) => false
      );
    } catch (e) {
      if (!context.mounted) return;
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _showAddRequestDialog() {
    String? name;
    String? address;
    int? age;
    String? parentsName;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add New Request', style: textStyle_DM20W500()),
        content: SingleChildScrollView(
          child: Container( width: 500, margin: EdgeInsets.all(10),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image Picker
                  GestureDetector(
                    onTap: () async {
                      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setState(() {
                          _selectedImage = image;
                        });
                        setState(() {

                        });
                      }
                    },
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _selectedImage != null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add_photo_alternate, size: 50),
                                Text('Image selected'),
                              ],
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add_photo_alternate, size: 50),
                                Text('Select Image'),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Name Field (Optional)
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Name (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value){ name = value;},
                    onSaved: (value) => name = value,
                  ),
                  const SizedBox(height: 16),

                  // Address Field
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Required field' : null,
                    onChanged: (value) {address = value;},
                    onSaved: (value) => address = value,
                  ),
                  const SizedBox(height: 16),

                  // Age Field
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Age',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value?.isEmpty ?? true ? 'Required field' : null,
                    onChanged: (value) { address = value;},
                    onSaved: (value) => age = int.tryParse(value ?? ''),
                  ),
                  const SizedBox(height: 16),

                  // Parents Name Field
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Parents Name (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) { address = value;},
                    onSaved: (value) => parentsName = value,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : () => _submitRequest(
                    name: name,
                    address: address,
                    age: age,
                    parentsName: parentsName,
                  ),
                  child: _isSubmitting 
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white)
                      )
                    : const Text('Submit'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                  child: Text('Close', style: textStyle_DM14W500()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submitRequest({String? name, String? address, int? age, String? parentsName,}) async {
    if (!_formKey.currentState!.validate() || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields and select an image')),
      );
      return;
    }
    _formKey.currentState!.save();
    
    // Additional validation for required fields
    if (address == null || age == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address and age are required')),
      );
      return;
    }

    try {
      setState(() {
        _isSubmitting = true;
      });

      // 2. Get current user ID
      final userId = await authService.getCurrentUserId();
      if (userId == null) throw Exception('User not logged in');

      // 1. Upload image to Storage
      final storage = Storage(client);
      final uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_${ID.unique()}.jpg';
      final bytes = await _selectedImage!.readAsBytes();
      print("Hereeeee ${_selectedImage!.path}");
      final file = await storage.createFile(
        bucketId: '67af7ba800207ddd38d8',
        fileId: ID.unique(),
        file: InputFile.fromBytes(
          bytes: bytes,
          filename: uniqueFileName,
        ),
      );

      final imgURL = 'https://cloud.appwrite.io/v1/storage/buckets/67af7ba800207ddd38d8/files/${file.$id}/view?project=67af79690014346058a3';
      
      // 3. Create request document
      final databases = Databases(client);
      await databases.createDocument(
        databaseId: '67af7bef0029022fab8e',
        collectionId: '67af9ea800100bd9ccab',
        documentId: ID.unique(),
        data: {
          'img': imgURL,
          'name': name,
          'address': address,
          'age': age,
          'parentsName': parentsName,
          'status': 'WAITING',
          // 'userDetails': databases.getDocument(
          //   databaseId: '67af7bef0029022fab8e',
          //   collectionId: '67af7bfd0037044e42ef', 
          //   documentId: userId
          // ), 
          'userDetails': userId,
          // 'childDetails': null,
        },
      );
      
      // 4. Close dialog and show success message
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request added successfully')),
      );
      
      // 5. Refresh the requests list
      await fetchUserRequests();
      
    } catch (e) {
      print('Error: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding request: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryLightColor,
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: SingleChildScrollView(
          child: Column(children: [
            // Title Bar Container
            Container(width: double.infinity, height: 100, margin: EdgeInsets.symmetric(horizontal: 20), color: kPrimaryLightColor,
              child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("User Dashboard", style: textStyle_DM30W500(),),
                  Row(
                    children: [
                      Container(width: 200, height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _showAddRequestDialog,
                          icon: const Icon(Icons.upload_file),
                          label: Text("Add New Request"),
                        ),
                      ),
                      SizedBox(width: 10,),
                      Tooltip(
                        message: 'logout',
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () => _handleLogout(context),
                            icon: const Icon(Icons.logout, color: Colors.black,),
                          ),
                        ),
                      ),
                    ],
                  ),

                ],
              ),
            ),

            Container( margin: EdgeInsets.symmetric(horizontal: 20),
              child: Row( mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Your Requests", style: textStyle_DM24W500(),),
                ],
              ),
            ),
            SizedBox(height: 20,),

            // Grid View Container
            Container(
              child: isLoading
                ? Center(child: CircularProgressIndicator())
                : userRequests.isEmpty
                  ? Center(child: Text('No requests found', style: textStyle_DM24W500()))
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        direction: Axis.horizontal,
                        children: userRequests.map((request) =>
                          gridCard(
                            img: request['img'],  // Required field
                            address: request['address'],  // Required field
                            age: request['age'],  // Required field
                            status: request['status'],  // Required field
                            // Optional fields with null handling
                            name: request['name'],  // Can be null
                            parentsName: request['parentsName'],  // Can be null
                            userDetails: request['userDetails'],  // Can be null
                            childDetails: request['childDetails'],  // Can be null
                          ),
                        ).toList(),
                      ),
                    ),
            ),


          ],),
        ),
      ),
    );
  }
}