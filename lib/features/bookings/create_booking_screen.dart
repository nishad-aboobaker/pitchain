import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/services/booking_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/distance_calculator.dart';
import '../../models/workshop_model.dart';

class CreateBookingScreen extends StatefulWidget {
  const CreateBookingScreen({super.key});

  @override
  State<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bookingService = BookingService();
  final _storageService = StorageService();
  final _authService = AuthService();
  final _locationService = LocationService();
  final _imagePicker = ImagePicker();
  
  final _vehicleModelController = TextEditingController();
  final _problemController = TextEditingController();
  
  List<File> _selectedImages = [];
  Position? _currentPosition;
  bool _isLoading = false;

  @override
  void dispose() {
    _vehicleModelController.dispose();
    _problemController.dispose();
    super.dispose();
  }

  Future<void> _getLocation() async {
    try {
      setState(() => _isLoading = true);
      Position position = await _locationService.getCurrentLocation();
      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location captured successfully')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      setState(() {
        _selectedImages = images.map((xFile) => File(xFile.path)).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick images: $e')),
        );
      }
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture your location first')),
      );
      return;
    }

    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final WorkshopModel workshop = args['workshop'];
    
    // Calculate distance from current position to workshop
    final double distance = DistanceCalculator.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      workshop.latitude,
      workshop.longitude,
    );

    setState(() => _isLoading = true);

    try {
      // Upload images
      List<String> imageUrls = [];
      if (_selectedImages.isNotEmpty) {
        imageUrls = await _storageService.uploadMultipleImages(
          _selectedImages,
          'booking_images',
        );
      }

      // Create booking
      await _bookingService.createBooking(
        userId: _authService.currentUser!.uid,
        workshopId: workshop.workshopId,
        vehicleModel: _vehicleModelController.text.trim(),
        problem: _problemController.text.trim(),
        images: imageUrls,
        distance: distance,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking created successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final WorkshopModel workshop = args['workshop'];

    return Scaffold(
      appBar: AppBar(title: const Text('Create Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Workshop: ${workshop.workshopName}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vehicleModelController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Model',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.validateRequired(v, 'Vehicle Model'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _problemController,
                decoration: const InputDecoration(
                  labelText: 'Problem Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (v) => Validators.validateRequired(v, 'Problem Description'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _getLocation,
                icon: const Icon(Icons.location_on),
                label: Text(_currentPosition == null 
                    ? 'Capture Your Location' 
                    : 'Location Captured'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _currentPosition == null ? null : Colors.green,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.image),
                label: Text(_selectedImages.isEmpty
                    ? 'Add Images (Optional)'
                    : '${_selectedImages.length} images selected'),
              ),
              if (_selectedImages.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Image.file(_selectedImages[index]),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitBooking,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Submit Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
