import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../util.dart';

class gridCard extends StatefulWidget{
  final String img;
  final String? name;  // Nullable
  final String address;
  final int age;
  final String? parentsName;  // Nullable
  final String status;
  final dynamic? userDetails;  // Nullable
  final dynamic? childDetails;  // Nullable

  const gridCard({
    Key? key,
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
  State<gridCard> createState() => _gridCardState();
}

class _gridCardState extends State<gridCard> {
@override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 360,
      margin: const EdgeInsets.all(5),
      child: Card(
        color: Colors.white,
        elevation: 0,
        child: Column(
          children: [
            // Image Section (1/3 of container)
            SizedBox(
              height: 150,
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
              padding: const EdgeInsets.all(12.0),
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
                  
                  // Show Info Button (only for FOUND status)
                  if (widget.status == 'FOUND')
                    Container(height: 40, margin: EdgeInsets.only(left: 5, right: 5, top: 10),
                      child: ElevatedButton.icon(
                        onPressed: () => _showDetailsDialog(context),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Show Info'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF26F3F),
                          foregroundColor: Colors.white,
                        ),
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