import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../providers/location_provider.dart';
import '../../models/home_location.dart';

class HomeLocationPage extends StatefulWidget {
  const HomeLocationPage({super.key});

  @override
  State<HomeLocationPage> createState() => _HomeLocationPageState();
}

class _HomeLocationPageState extends State<HomeLocationPage> {
  bool _isLoading = false;
  double _selectedRadius = 500;

  @override
  void initState() {
    super.initState();
    final provider = context.read<LocationProvider>();
    if (provider.hasHomeLocation) {
      _selectedRadius = provider.guardRadius.toDouble();
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('需要位置权限才能获取地址')),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('位置权限被永久拒绝，请在设置中开启')),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String address = '未知地址';
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        address = '${p.country ?? ''}${p.administrativeArea ?? ''}'
            '${p.locality ?? ''}${p.subLocality ?? ''}${p.street ?? ''}';
      }

      final homeLocation = HomeLocation(
        address: address,
        latitude: position.latitude,
        longitude: position.longitude,
        updateTime: DateTime.now(),
        radius: _selectedRadius.round(),
      );

      if (mounted) {
        context.read<LocationProvider>().setHomeLocation(homeLocation);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('家庭地址已更新: $address')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('获取位置失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('家庭地址')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Icon(Icons.home,
                size: 80,
                color: theme.colorScheme.primary.withAlpha(77)),
            const SizedBox(height: 24),
            Text('当前家庭地址',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.location_on,
                        color: theme.colorScheme.primary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        locationProvider.homeAddress,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (locationProvider.hasHomeLocation) ...[
              const SizedBox(height: 12),
              Text(
                '坐标: ${locationProvider.homeLocation!.latitude.toStringAsFixed(6)}, '
                '${locationProvider.homeLocation!.longitude.toStringAsFixed(6)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 32),

            // 围栏半径设置
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.radar,
                            size: 20, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          '安全区域半径',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_selectedRadius.round()} 米',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: _selectedRadius,
                      min: 100,
                      max: 2000,
                      divisions: 19,
                      label: '${_selectedRadius.round()} 米',
                      onChanged: (val) {
                        setState(() => _selectedRadius = val);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('100米',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        Text('1000米',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        Text('2000米',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '设置家庭地址后，位置守护功能将以此地址为中心\n监控您的安全区域',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _getCurrentLocation,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.my_location),
                label: Text(_isLoading ? '获取中...' : '获取当前位置并设为家庭地址'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
