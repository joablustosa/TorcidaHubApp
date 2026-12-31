import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../constants/app_colors.dart';

class OwnerVisitsScreen extends StatefulWidget {
  const OwnerVisitsScreen({super.key});

  @override
  State<OwnerVisitsScreen> createState() => _OwnerVisitsScreenState();
}

class _OwnerVisitsScreenState extends State<OwnerVisitsScreen> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  String? _error;
  List<dynamic> _visits = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _apiService.initialize();
      final visits = await _apiService.getOwnerVisits();
      setState(() {
        _visits = visits;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _confirm(int id) async {
    await _apiService.confirmOwnerVisit(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visitas da casa')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: _visits.length,
                    itemBuilder: (context, index) {
                      final visit = Map<String, dynamic>.from(_visits[index] as Map);
                      final id = visit['id'] ?? visit['Id'];
                      final status = visit['status'];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: AppColors.cardBorderRadius,
                          border: Border.all(color: AppColors.primaryBorder),
                          boxShadow: AppColors.cardShadow,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          title: Text(
                            visit['responsible']?.toString() ?? 'Visita',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text('${visit['visit_date'] ?? visit['visitDate'] ?? ''} · status $status'),
                          trailing: status == 1
                              ? const Icon(Icons.check_circle, color: AppColors.success)
                              : TextButton(
                                  onPressed: id == null ? null : () => _confirm(id as int),
                                  child: const Text('Confirmar'),
                                ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
