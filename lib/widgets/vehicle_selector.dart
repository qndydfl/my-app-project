import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_state_provider.dart';

class VehicleSelector extends StatefulWidget {
  const VehicleSelector({super.key});

  @override
  State<VehicleSelector> createState() => _VehicleSelectorState();
}

class _VehicleSelectorState extends State<VehicleSelector> {
  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    final prefs = await SharedPreferences.getInstance();
    final vehicleCount = prefs.getInt('vehicle_count') ?? 0;
    
    final vehicles = <Vehicle>[];
    for (int i = 0; i < vehicleCount; i++) {
      final model = prefs.getString('vehicle_${i}_model') ?? '';
      final plateNumber = prefs.getString('vehicle_${i}_plate') ?? '';
      final type = prefs.getString('vehicle_${i}_type') ?? '';
      
      if (model.isNotEmpty && plateNumber.isNotEmpty) {
        vehicles.add(Vehicle(
          model: model,
          plateNumber: plateNumber,
          type: type,
        ));
      }
    }
    
    setState(() {
      _vehicles = vehicles;
      if (_vehicles.isNotEmpty) {
        _selectedVehicle = _vehicles.first;
        _updateSelectedVehicle();
      }
    });
  }

  Future<void> _saveVehicles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('vehicle_count', _vehicles.length);
    
    for (int i = 0; i < _vehicles.length; i++) {
      await prefs.setString('vehicle_${i}_model', _vehicles[i].model);
      await prefs.setString('vehicle_${i}_plate', _vehicles[i].plateNumber);
      await prefs.setString('vehicle_${i}_type', _vehicles[i].type);
    }
  }

  void _updateSelectedVehicle() {
    if (_selectedVehicle != null) {
      final provider = Provider.of<AppStateProvider>(context, listen: false);
      provider.setSelectedVehicle('${_selectedVehicle!.model} (${_selectedVehicle!.plateNumber})');
    }
  }

  void _addVehicle() async {
    final result = await showDialog<Vehicle>(
      context: context,
      builder: (context) => const _AddVehicleDialog(),
    );

    if (result != null) {
      setState(() {
        _vehicles.add(result);
        _selectedVehicle = result;
      });
      await _saveVehicles();
      _updateSelectedVehicle();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('차량이 추가되었습니다')),
        );
      }
    }
  }

  void _editVehicle(int index) async {
    final result = await showDialog<Vehicle>(
      context: context,
      builder: (context) => _AddVehicleDialog(vehicle: _vehicles[index]),
    );

    if (result != null) {
      setState(() {
        _vehicles[index] = result;
        if (_selectedVehicle == _vehicles[index]) {
          _selectedVehicle = result;
        }
      });
      await _saveVehicles();
      _updateSelectedVehicle();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('차량 정보가 수정되었습니다')),
        );
      }
    }
  }

  void _deleteVehicle(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('차량 삭제'),
        content: const Text('이 차량을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        if (_selectedVehicle == _vehicles[index]) {
          _selectedVehicle = _vehicles.length > 1 ? _vehicles.first : null;
        }
        _vehicles.removeAt(index);
      });
      await _saveVehicles();
      _updateSelectedVehicle();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('차량이 삭제되었습니다')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '선택된 차량',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (_selectedVehicle != null)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Icon(
                          _getVehicleIcon(_selectedVehicle!.type),
                          color: Colors.white,
                        ),
                      ),
                      title: Text(_selectedVehicle!.model),
                      subtitle: Text('${_selectedVehicle!.plateNumber} • ${_selectedVehicle!.type}'),
                      trailing: Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  )
                else
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('선택된 차량이 없습니다'),
                      subtitle: Text('차량을 추가해주세요'),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _vehicles.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '등록된 차량이 없습니다',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '하단의 + 버튼을 눌러 차량을 추가해보세요',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _vehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = _vehicles[index];
                      final isSelected = vehicle == _selectedVehicle;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300],
                            child: Icon(
                              _getVehicleIcon(vehicle.type),
                              color: isSelected ? Colors.white : Colors.grey[600],
                            ),
                          ),
                          title: Text(vehicle.model),
                          subtitle: Text('${vehicle.plateNumber} • ${vehicle.type}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _editVehicle(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteVehicle(index),
                              ),
                            ],
                          ),
                          onTap: () {
                            setState(() {
                              _selectedVehicle = vehicle;
                            });
                            _updateSelectedVehicle();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addVehicle,
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _getVehicleIcon(String type) {
    switch (type.toLowerCase()) {
      case '승용차':
        return Icons.directions_car;
      case 'suv':
        return Icons.drive_eta;
      case '트럭':
        return Icons.local_shipping;
      case '밴':
        return Icons.airport_shuttle;
      default:
        return Icons.directions_car;
    }
  }
}

class Vehicle {
  final String model;
  final String plateNumber;
  final String type;

  Vehicle({
    required this.model,
    required this.plateNumber,
    required this.type,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vehicle &&
          runtimeType == other.runtimeType &&
          model == other.model &&
          plateNumber == other.plateNumber &&
          type == other.type;

  @override
  int get hashCode => model.hashCode ^ plateNumber.hashCode ^ type.hashCode;
}

class _AddVehicleDialog extends StatefulWidget {
  final Vehicle? vehicle;

  const _AddVehicleDialog({this.vehicle});

  @override
  State<_AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends State<_AddVehicleDialog> {
  late TextEditingController _modelController;
  late TextEditingController _plateController;
  String _selectedType = '승용차';
  
  final List<String> _vehicleTypes = ['승용차', 'SUV', '트럭', '밴'];

  @override
  void initState() {
    super.initState();
    _modelController = TextEditingController(text: widget.vehicle?.model ?? '');
    _plateController = TextEditingController(text: widget.vehicle?.plateNumber ?? '');
    _selectedType = widget.vehicle?.type ?? '승용차';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.vehicle == null ? '차량 추가' : '차량 수정'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _modelController,
            decoration: const InputDecoration(
              labelText: '차량 모델',
              border: OutlineInputBorder(),
              hintText: '예: 소나타, 아반떼, 카니발',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _plateController,
            decoration: const InputDecoration(
              labelText: '차량 번호',
              border: OutlineInputBorder(),
              hintText: '예: 12가1234',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: '차량 종류',
              border: OutlineInputBorder(),
            ),
            items: _vehicleTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedType = value;
                });
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_modelController.text.isNotEmpty && _plateController.text.isNotEmpty) {
              final vehicle = Vehicle(
                model: _modelController.text,
                plateNumber: _plateController.text,
                type: _selectedType,
              );
              Navigator.of(context).pop(vehicle);
            }
          },
          child: Text(widget.vehicle == null ? '추가' : '수정'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _modelController.dispose();
    _plateController.dispose();
    super.dispose();
  }
}
