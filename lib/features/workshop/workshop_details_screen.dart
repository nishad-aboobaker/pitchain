import 'package:flutter/material.dart';
import '../../models/workshop_model.dart';

class WorkshopDetailsScreen extends StatelessWidget {
  const WorkshopDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final WorkshopModel workshop = args['workshop'];
    final double distance = args['distance'];

    return Scaffold(
      appBar: AppBar(title: Text(workshop.workshopName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workshop.workshopName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('Owner: ${workshop.ownerName}'),
                    Text('Phone: ${workshop.phone}'),
                    Text('Email: ${workshop.email}'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 20),
                        Text(' ${distance.toStringAsFixed(2)} km away'),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber),
                        Text(' ${workshop.rating.toStringAsFixed(1)} Rating'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/create-booking',
                    arguments: {'workshop': workshop, 'distance': distance},
                  );
                },
                child: const Text('Request Service'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
