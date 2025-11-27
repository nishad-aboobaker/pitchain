import 'package:flutter/material.dart';
import '../../core/services/booking_service.dart';
import '../../core/services/workshop_service.dart';
import '../../core/services/auth_service.dart';
import '../../models/booking_model.dart';

class PartnerRequestsScreen extends StatefulWidget {
  const PartnerRequestsScreen({super.key});

  @override
  State<PartnerRequestsScreen> createState() => _PartnerRequestsScreenState();
}

class _PartnerRequestsScreenState extends State<PartnerRequestsScreen> {
  final _bookingService = BookingService();
  final _workshopService = WorkshopService();
  final _authService = AuthService();

  Future<void> _acceptBooking(String bookingId) async {
    try {
      await _bookingService.updateBookingStatus(bookingId, 'accepted');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking accepted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _rejectBooking(String bookingId) async {
    try {
      // Check if workshop can reject
      bool canReject = await _workshopService.canReject(_authService.currentUser!.uid);
      
      if (!canReject) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rejection limit reached')),
          );
        }
        return;
      }

      await _bookingService.updateBookingStatus(bookingId, 'rejected');
      await _workshopService.incrementRejectionCount(_authService.currentUser!.uid);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking rejected')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _updateStatus(String bookingId, String status) async {
    try {
      await _bookingService.updateBookingStatus(bookingId, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status updated to $status')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'rejected':
        return Colors.red;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Service Requests')),
      body: StreamBuilder<List<BookingModel>>(
        stream: _bookingService.streamWorkshopBookings(_authService.currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<BookingModel> bookings = snapshot.data ?? [];

          if (bookings.isEmpty) {
            return const Center(child: Text('No requests yet'));
          }

          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              BookingModel booking = bookings[index];
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  title: Text('Request #${booking.bookingId.substring(0, 8)}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vehicle: ${booking.vehicleModel}'),
                      Text('Distance: ${booking.distance.toStringAsFixed(2)} km'),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(
                      booking.status.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    backgroundColor: _getStatusColor(booking.status),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Problem: ${booking.problem}'),
                          const SizedBox(height: 8),
                          Text('Submitted: ${booking.timestamp.toString().substring(0, 16)}'),
                          if (booking.images.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text('Images:'),
                            SizedBox(
                              height: 100,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: booking.images.length,
                                itemBuilder: (context, imgIndex) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Image.network(booking.images[imgIndex]),
                                  );
                                },
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          if (booking.status == 'pending') ...[
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _acceptBooking(booking.bookingId),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text('Accept'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _rejectBooking(booking.bookingId),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (booking.status == 'accepted') ...[
                            ElevatedButton(
                              onPressed: () => _updateStatus(booking.bookingId, 'in_progress'),
                              child: const Text('Mark as In Progress'),
                            ),
                          ],
                          if (booking.status == 'in_progress') ...[
                            ElevatedButton(
                              onPressed: () => _updateStatus(booking.bookingId, 'completed'),
                              child: const Text('Mark as Completed'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
