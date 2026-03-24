import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/screens/full_screen_image_viewer.dart';

class ProfilePictureViewCard extends StatelessWidget {
  final int index;
  final String? id;
  final String? name;
  final String? image;
  final String? status;
  final String? age;

  const ProfilePictureViewCard({
    Key? key,
    required this.index,
    this.id,
    this.name,
    this.image,
    this.status,
    this.age,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                if (image != null && image!.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullScreenImage(
                        imageUrl: image!,
                      ),
                    ),
                  );
                }
              },
              child: Hero(
                tag: "profile_$index",
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    image ?? '',
                    height: 90,
                    width: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 90,
                        width: 90,
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.person, size: 40),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text("ID: $id"),
                  const SizedBox(height: 5),
                  Text("Status: $status"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}