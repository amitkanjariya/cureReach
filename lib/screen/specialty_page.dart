import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'appointment_booking.dart';

class SpecialtyPage extends StatelessWidget {
  final String specialty;

  const SpecialtyPage({super.key, required this.specialty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("$specialty Specialists"),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('doctors')
            .where('specialization', isEqualTo: specialty[0].toUpperCase() + specialty.substring(1).toLowerCase())
            .snapshots(),
        builder: (context, snapshot) {
          print('DEBUG: Specialty Page');
          print('Specialty being queried: ${specialty[0].toUpperCase() + specialty.substring(1).toLowerCase()}');
          print('Connection state: ${snapshot.connectionState}');

          if (snapshot.hasError) {
            print('Error in Firestore query: ${snapshot.error}');
            print('Error stack trace: ${snapshot.stackTrace}');
            return Center(
              child: Text(
                "Error loading doctors: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            print('No data in snapshot');
            return const Center(
              child: Text(
                "No data available",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            );
          }

          var doctors = snapshot.data!.docs;
          print('Number of doctors found: ${doctors.length}');

          doctors.forEach((doc) {
            print('Doctor ID: ${doc.id}');
            print('Doctor Data: ${doc.data()}');
          });

          if (doctors.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "No doctors found for this specialty",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Searching for: $specialty",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              var doctorDoc = doctors[index];
              var doctorData = doctorDoc.data() as Map<String, dynamic>;

              double rating = 0.0;
              if (doctorData["rating"] != null) {
                try {
                  rating = double.parse(
                    doctorData["rating"].toString().split('/')[0],
                  );
                } catch (e) {
                  print('Error parsing rating: ${doctorData["rating"]}');
                }
              }

              var doctor = {
                "id": doctorDoc.id,
                "Name": doctorData["Name"] ?? "Unknown Doctor",
                "Specialization":
                    doctorData["specialization"] ?? "No Specialization",
                "profile_pic": doctorData["profile_pic"] ?? "",
                "Experience": doctorData["Experience"] ?? "0",
                "fee": doctorData["fee"] ?? "N/A",
                "rating": rating,
              };

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey[300],
                            backgroundImage:
                                doctor['profile_pic'].isNotEmpty
                                    ? NetworkImage(doctor['profile_pic'])
                                    : null,
                            child:
                                doctor['profile_pic'].isEmpty
                                    ? Image.asset(
                                      'assets/avatar.png',
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    )
                                    : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doctor['Name'],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${doctor['Experience']} years experience",
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Fees: Rs${doctor['fee']}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Text(
                                      "Rating: ",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    doctor['rating'] > 0
                                        ? Row(
                                          children: List.generate(5, (
                                            starIndex,
                                          ) {
                                            return Icon(
                                              starIndex < doctor['rating']
                                                  ? Icons.star
                                                  : Icons.star_border,
                                              color: Colors.amber,
                                              size: 20,
                                            );
                                          }),
                                        )
                                        : const Text(
                                          "No ratings yet",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => AppointmentBookingPage(
                                      doctorName:
                                          doctor['Name'], // ✅ FIX: Removed doctorId
                                    ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Book Appointment",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}