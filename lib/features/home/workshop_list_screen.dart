import 'package:flutter/material.dart';
import '../../core/services/workshop_service.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/distance_calculator.dart';
import '../../models/workshop_model.dart';
import 'package:geolocator/geolocator.dart';

class WorkshopListScreen extends StatefulWidget {
  const WorkshopListScreen({super.key});

  @override
  State<WorkshopListScreen> createState() => _WorkshopListScreenState();
}

class _WorkshopListScreenState extends State<WorkshopListScreen> {
  final _workshopService = WorkshopService();
  final _locationService = LocationService();
  
  List<WorkshopModel> _workshops = [];
  Position? _currentPosition;
  bool _isLoading = true;
  String _sortBy = 'distance'; // distance or rating

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Get current location
      _currentPosition = await _locationService.getCurrentLocation();
      
      // Get workshops
      List<WorkshopModel> workshops = await _workshopService.getAllWorkshops();
      
      setState(() {
        _workshops = workshops;
        _isLoading = false;
      });
      
      _sortWorkshops();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _sortWorkshops() {
    if (_currentPosition == null) return;
    
    setState(() {
      if (_sortBy == 'distance') {
        _workshops.sort((a, b) {
          double distA = DistanceCalculator.calculateDistance(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            a.latitude,
            a.longitude,
          );
          double distB = DistanceCalculator.calculateDistance(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            b.latitude,
            b.longitude,
          );
          return distA.compareTo(distB);
        });
      } else {
        _workshops.sort((a, b) => b.rating.compareTo(a.rating));
      }
    });
  }

  double _getDistance(WorkshopModel workshop) {
    if (_currentPosition == null) return 0.0;
    return DistanceCalculator.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      workshop.latitude,
      workshop.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Workshops'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => _sortBy = value);
              _sortWorkshops();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'distance', child: Text('Sort by Distance')),
              const PopupMenuItem(value: 'rating', child: Text('Sort by Rating')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _workshops.isEmpty
              ? const Center(child: Text('No workshops found'))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    itemCount: _workshops.length,
                    itemBuilder: (context, index) {
                      WorkshopModel workshop = _workshops[index];
                      double distance = _getDistance(workshop);
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(workshop.workshopName),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Owner: ${workshop.ownerName}'),
                              Text('Distance: ${distance.toStringAsFixed(2)} km'),
                              Row(
                                children: [
                                  const Icon(Icons.star, size: 16, color: Colors.amber),
                                  Text(' ${workshop.rating.toStringAsFixed(1)}'),
                                ],
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/workshop-details',
                              arguments: {
                                'workshop': workshop,
                                'distance': distance,
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
