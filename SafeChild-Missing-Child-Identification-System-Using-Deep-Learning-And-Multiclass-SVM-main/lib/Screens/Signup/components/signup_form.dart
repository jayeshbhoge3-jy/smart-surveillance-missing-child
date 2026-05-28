import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:image_picker/image_picker.dart';
import '../../../components/already_have_an_account_acheck.dart';
import '../../../constants.dart';
import '../../../services/auth_service.dart';
import '../../Login/login_screen.dart';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SignUpForm extends StatefulWidget {
  const SignUpForm({Key? key,}) : super(key: key);

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  XFile? _panCardImage;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();
  int? _serverOtp;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  
  Future<void> _pickPanCard() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _panCardImage = image;
      });
    }
  }

  /// 1. Call your Flask endpoint to send the OTP.
  Future<bool> _requestOtp() async {
    final url = Uri.parse('http://127.0.0.1:5000/send_otp');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({ 'email': _emailController.text.trim() }),
    );
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      if (data['success'] == true) {
        _serverOtp = data['otp'];            // save for demo
        return true;
      }
    }
    return false;
  }

  /// Shows a dialog to input the OTP
  Future<bool> _verifyOtpDialog() async {
    String? input;
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter OTP'),
        content: TextField(
          keyboardType: TextInputType.number,
          onChanged: (value) => input = value,
          decoration: const InputDecoration(hintText: '6-digit code'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final entered = int.tryParse(input ?? '');
              Navigator.of(context).pop(entered == _serverOtp);
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate() || _panCardImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and upload PAN card')),
      );
      return;
    }

    setState(() => _isLoading = true);


    // --- REQUEST OTP ---
    final ok = await _requestOtp();
    if (!ok) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send OTP')),
      );
      return;
    }

    // --- VERIFY OTP ---
    final valid = await _verifyOtpDialog();
    if (!valid) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wrong OTP. Try again.')),
      );
      return;
    }


    try {
      final client = Client()
          .setEndpoint('https://cloud.appwrite.io/v1')
          .setProject('67af79690014346058a3');
      
      final account = Account(client);
      final storage = Storage(client);
      final databases = Databases(client);

      // 1. Create user account
      final user = await account.create(
        userId: ID.unique(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
      );

      // 4. Login with new account
      final authService = AuthService();
      await authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      print("Here");
      // 2. Upload PAN card image
      final bytes = await _panCardImage!.readAsBytes();
      print("Hereeeee ${_panCardImage!.path}");
      final file = await storage.createFile(
        bucketId: '67afa04d0027083ca4c8',
        fileId: ID.unique(),
        file: InputFile.fromBytes(
          bytes: bytes,
          filename: '${user.$id}_pan.jpg',
        ),
      );

      print("Here2");
      // Get file URL string instead of Future<Uint8List>
      final panURL = 'https://cloud.appwrite.io/v1/storage/buckets/67afa04d0027083ca4c8/files/${file.$id}/view?project=67af79690014346058a3&mode=admin';

      print("Here3");
      // 3. Create user details document
      await databases.createDocument(
        databaseId: '67af7bef0029022fab8e',
        collectionId: '67af7bfd0037044e42ef',
        documentId: user.$id,
        data: {
          'name': _nameController.text.trim(),
          'address': _addressController.text.trim(),
          'panCard': panURL,  // Now this is a string URL
          'email': _emailController.text.trim(),
          'userID': user.$id,
          'mobile': _mobileController.text.trim(),
          // 'userRequests': [], // Empty array for relationship
        },
      );


      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/user-dashboard');

    } catch (e) {
      print("Errorrrr");
      // Handle error and rollback
      _handleRollback(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleRollback(String error) async {
    // Implement rollback logic here
    if (!mounted) return;
    print("Error: $error");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Signup failed: $error')),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            cursorColor: kPrimaryColor,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
            decoration: const InputDecoration(
              hintText: "Your Name",
              prefixIcon: Padding(
                padding: EdgeInsets.all(defaultPadding),
                child: Icon(Icons.person),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              cursorColor: kPrimaryColor,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText: "Your Email",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.email),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: TextFormField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              cursorColor: kPrimaryColor,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your mobile number';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText: "Your Mobile",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.phone),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: TextFormField(
              controller: _addressController,
              textInputAction: TextInputAction.next,
              maxLines: 3,
              cursorColor: kPrimaryColor,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your address';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText: "Your Address",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.location_on),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: TextFormField(
              controller: _passwordController,
              textInputAction: TextInputAction.done,
              obscureText: true,
              cursorColor: kPrimaryColor,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText: "Your Password",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.lock),
                ),
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _pickPanCard,
            icon: const Icon(Icons.upload_file),
            label: Text(_panCardImage == null 
              ? "Upload PAN Card" 
              : "PAN Card Selected"),
          ),
          const SizedBox(height: defaultPadding),
          _isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _handleSignUp,
                  child: Text("Sign Up".toUpperCase()),
                ),
          const SizedBox(height: defaultPadding),
          AlreadyHaveAnAccountCheck(
            login: false,
            press: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}