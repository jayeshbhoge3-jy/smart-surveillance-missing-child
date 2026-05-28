import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// import 'package:json_annotation/json_annotation.dart';
import 'package:appwrite/appwrite.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../util.dart';
import '../admin_dashboard.dart';

class adminGridCard extends StatefulWidget{
  final String documentId;
  final String img;
  final String? name;  // Nullable
  final String address;
  final int age;
  final String? parentsName;  // Nullable
  final String status;
  final dynamic? userDetails;  // Nullable
  final dynamic? childDetails;  // Nullable

  const adminGridCard({
    Key? key,
    required this.documentId,
    required this.img,
    this.name,  // Optional
    required this.address,
    required this.age,
    this.parentsName,  // Optional
    required this.status,
    this.userDetails,  // Optional
    this.childDetails,  // Optional
  }) : super(key: key);

  @override
  State<adminGridCard> createState() => _adminGridCardState();
}

class _adminGridCardState extends State<adminGridCard> {
  bool isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      height: 400, // Increased height to accommodate buttons
      margin: const EdgeInsets.all(5),
      child: Card(
        color: Colors.white,
        elevation: 0,
        child: Column(
          children: [
            // Image Section (1/3 of container)
            SizedBox(
              height: 180,
              width: double.infinity,
              child: CachedNetworkImage(
                imageUrl: widget.img,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),

            // Details Section
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 12, top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name ?? 'Name not provided', style: textStyle_DM16W500()),
                  const SizedBox(height: 8),

                  Text("Address: ${widget.address}",
                      style: textStyle_DM14Gray()),
                  const SizedBox(height: 4),

                  Text('Age: ${widget.age}',
                      style: textStyle_DM14Gray()),
                  const SizedBox(height: 4),

                  Text(widget.parentsName.toString().isNotEmpty ? "Parent's Name : ${widget.parentsName}" : 'Parent name not provided',
                      style: textStyle_DM14Gray()),
                  const SizedBox(height: 8),

                  // Status with Icon
                  _buildStatusWidget(),
                  const SizedBox(height: 15),

                  // Buttons Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Row(
                      children: [
                        // User Info Button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showUserDetailsDialog(context),
                            icon: const Icon(Icons.person),
                            label: const Text('User Info'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        
                        // Conditional Second Button
                        Expanded(
                          child: widget.status == 'FOUND'
                            ? ElevatedButton.icon(
                                onPressed: () => _showDetailsDialog(context),
                                icon: const Icon(Icons.child_care),
                                label: const Text('Child Info'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF26F3F),
                                ),
                              )
                            : ElevatedButton.icon(
                                onPressed: isSearching ? null : () => _searchFace(context),
                                icon: isSearching 
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.search),
                                label: Text(isSearching ? 'Searching...' : 'Search'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusWidget() {
    IconData icon;
    TextStyle style;

    switch (widget.status) {
      case 'WAITING':
        icon = Icons.hourglass_empty;
        style = textStyle_DM14Gray();
        break;
      case 'FOUND':
        icon = Icons.check_circle;
        style = const TextStyle(
          color: Colors.green,
          fontSize: 14,
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w500,
        );
        break;
      case 'NOT_FOUND':
        icon = Icons.cancel;
        style = const TextStyle(
          color: Colors.red,
          fontSize: 14,
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w500,
        );
        break;
      default:
        icon = Icons.info;
        style = textStyle_DM14Gray();
    }

    return Row(
      children: [
        Text("Status: ", style: style),
        Icon(icon, size: 16, color: style.color),
        const SizedBox(width: 4),
        Text(widget.status, style: style),
      ],
    );
  }

  void _showUserDetailsDialog(BuildContext context) async {
    if (widget.userDetails == null || widget.userDetails.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No associated user, Request added by Admin.')),);
      return;
    }

    try {
      print("UserDetails ${widget.userDetails}");

      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('User Details', style: textStyle_DM20W500()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('User ID', widget.userDetails['userID']?.toString() ?? 'N/A'),
              _buildDetailRow('Name', widget.userDetails['name']?.toString() ?? 'N/A'),
              _buildDetailRow('Email', widget.userDetails['email']?.toString() ?? 'N/A'),
              _buildDetailRow('Mobile', widget.userDetails['mobile']?.toString() ?? 'N/A'),
              _buildDetailRow('Address', widget.userDetails['address']?.toString() ?? 'N/A'),
              if (widget.userDetails['panCard'] != null) ...[
                const SizedBox(height: 8),
                Text('Pan Card:', style: textStyle_DM14W500()),
                const SizedBox(height: 4),
                Container(
                  height: 200,
                  width: double.infinity,
                  child: Image.network(
                    widget.userDetails['panCard'],
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.error),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close', style: textStyle_DM14W500()),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user details: ${e.toString()}')),
      );
    }
  }

  Future<void> _searchFace(BuildContext context) async {
    if (widget.img == null) return;

    setState(() {
      isSearching = true;
    });

    try {
      final client = Client()
          .setEndpoint("https://cloud.appwrite.io/v1")
          .setProject("67af79690014346058a3")
          .setSelfSigned(status: true);
      final databases = Databases(client);

      if (!context.mounted) return;

      print("Fetching url: ${widget.img}");
      final childImgUrl = widget.img;
      if (childImgUrl == null) {
        throw Exception('Child image not found');
      }
      print("Url : $childImgUrl");

      print("Sending Post Request");
      // Make POST request to face search API
      final response = await http.post(
        Uri.parse('http://localhost:5000/find'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'childImg': childImgUrl}),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final childId = responseData['childId'];
        print("Child Id received: $childId");
        
        // print("User Details: ${widget.userDetails}");
        // print("Child Details: ${widget.childDetails}");
        print("Document Id: ${widget.documentId}");


        // Update the request status and childDetails in database
        await databases.updateDocument(
          databaseId: '67af7bef0029022fab8e',
          collectionId: '67af9ea800100bd9ccab',
          documentId: widget.documentId,
          data: {
            'status': childId.isNotEmpty ? 'FOUND' : 'NOT_FOUND',
            if (childId.isNotEmpty)
              'childDetails': childId,
            // if (childId.isNotEmpty) 'childDetails': databases.getDocument(
            //   databaseId: '67af7bef0029022fab8e',
            //   collectionId: '67afa0f9000c1f5730e8',
            //   documentId: childId,
            // ),
          },
        );

        if (!context.mounted) return;
        // Show success message and refresh page
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(childId.isNotEmpty 
            ? 'Match found!' 
            : 'No match found')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboard()),
        );
      } else {
        throw Exception('Failed to search face');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error during search: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  void _showDetailsDialog(BuildContext context) {
    if (widget.childDetails == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Child Details', style: textStyle_DM20W500()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Child ID', widget.childDetails['childID']?.toString() ?? 'N/A'),
            _buildDetailRow('Name', widget.childDetails['name']?.toString() ?? 'N/A'),
            _buildDetailRow('Age', widget.childDetails['age']?.toString() ?? 'N/A'),
            _buildDetailRow('Parents Name', widget.childDetails['parentsName']?.toString() ?? 'N/A'),
            _buildDetailRow('Parents Mobile', widget.childDetails['parentsMobile']?.toString() ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close', style: textStyle_DM14W500()),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text('$label:', style: textStyle_DM14W500()),
          ),
          Expanded(
            child: Text(value, style: textStyle_DM14Gray()),
          ),
        ],
      ),
    );
  }
}