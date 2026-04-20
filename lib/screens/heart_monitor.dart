import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/smartwatch_service.dart';
import '../models/heart_rate.dart';

class HeartMonitorScreen extends StatefulWidget {
  const HeartMonitorScreen({super.key});

  @override
  State<HeartMonitorScreen> createState() => _HeartMonitorScreenState();
}

class _HeartMonitorScreenState extends State<HeartMonitorScreen> {
  final _auth = AuthService();
  final _db = DatabaseService();
  final _watch = SmartwatchService();

  List<HeartRate> _readings = [];
  HeartRate? _latest;
  bool _loading = true;
  bool _logging = false;
  bool _watchConnected = false;

  @override
  void initState() {
    super.initState();
    _loadReadings();
  }

  Future<void> _loadReadings() async {
    setState(() => _loading = true);
    final uid = _auth.currentUserId;
    if (uid == null) return;
    final readings = await _db.getHeartRates(uid);
    if (!mounted) return;
    setState(() {
      _readings = readings;
      _latest = readings.isNotEmpty ? readings.first : null;
      _loading = false;
    });
  }

  Future<void> _logReading() async {
    if (!_watchConnected) {
      _showConnectDialog();
      return;
    }
    setState(() => _logging = true);
    try {
      final uid = _auth.currentUserId!;
      final hr = await _db.logHeartRate(uid);
      _watch.sendHeartRateAlert(hr.bpm);
      if (!mounted) return;
      if (hr.healthStatus != 'Normal') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Abnormal heart rate: ${hr.bpm} BPM (${hr.healthStatus})'),
          backgroundColor: Colors.orange,
        ));
      }
      _loadReadings();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  Future<void> _simulateReading() async {
    setState(() => _logging = true);
    try {
      final uid = _auth.currentUserId!;
      final hr = await _db.logHeartRate(uid);
      if (!mounted) return;
      _loadReadings();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Simulated reading: ${hr.bpm} BPM (${hr.healthStatus})'),
        backgroundColor: _bpmColor(hr.healthStatus),
      ));
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  void _showConnectDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('No Smartwatch Detected',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.watch_off_outlined, size: 52, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Cannot detect a heartbeat.\n'
              'Please connect a smartwatch to monitor your heart rate in real-time.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'Supported devices: WearOS, Apple Watch, Samsung Galaxy Watch.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              setState(() => _watchConnected = true);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Smartwatch connected (simulated)'),
                backgroundColor: Colors.green,
              ));
            },
            child: const Text('Simulate Connect'),
          ),
        ],
      ),
    );
  }

  Color _bpmColor(String status) {
    switch (status) {
      case 'Low':
        return Colors.blue.shade600;
      case 'High':
        return Colors.red.shade600;
      default:
        return Colors.green.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        title: const Text('Heart Rate Monitor',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1A1A2E))),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                Icon(
                  _watchConnected ? Icons.watch : Icons.watch_off_outlined,
                  size: 18,
                  color: _watchConnected
                      ? Colors.green.shade600
                      : Colors.grey.shade400,
                ),
                const SizedBox(width: 4),
                Text(
                  _watchConnected ? 'Connected' : 'No Watch',
                  style: TextStyle(
                      fontSize: 12,
                      color: _watchConnected
                          ? Colors.green.shade600
                          : Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReadings,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [

                  Center(
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                              color: (_latest != null
                                      ? _bpmColor(_latest!.healthStatus)
                                      : Colors.grey)
                                  .withValues(alpha: 0.15),
                              blurRadius: 24,
                              spreadRadius: 4)
                        ],
                        border: Border.all(
                          color: _latest != null
                              ? _bpmColor(_latest!.healthStatus)
                                  .withValues(alpha: 0.3)
                              : Colors.grey.shade200,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite,
                              color: _latest != null
                                  ? _bpmColor(_latest!.healthStatus)
                                  : Colors.grey.shade300,
                              size: 32),
                          const SizedBox(height: 6),
                          Text(
                            _latest != null ? '${_latest!.bpm}' : '--',
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.bold,
                              color: _latest != null
                                  ? _bpmColor(_latest!.healthStatus)
                                  : Colors.grey.shade300,
                            ),
                          ),
                          Text('BPM',
                              style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 14,
                                  letterSpacing: 1)),
                          if (_latest != null)
                            Text(
                              _latest!.healthStatus,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      _bpmColor(_latest!.healthStatus)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _logging ? null : _logReading,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: _logging
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.favorite_border),
                          label: Text(
                              _logging ? 'Measuring...' : 'Measure via Watch'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _logging ? null : _simulateReading,
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Simulate'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!_watchConnected)
                    GestureDetector(
                      onTap: _showConnectDialog,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.orange.shade700, size: 16),
                            const SizedBox(width: 8),
                            const Text(
                              'No smartwatch connected. Tap to connect.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),

                  const Text('Recent Readings',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 10),
                  if (_readings.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text('No readings yet.',
                            style: TextStyle(color: Colors.grey.shade400)),
                      ),
                    )
                  else
                    ..._readings.map((hr) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 6,
                                  offset: const Offset(0, 1))
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _bpmColor(hr.healthStatus)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.favorite,
                                    color: _bpmColor(hr.healthStatus),
                                    size: 16),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text('${hr.bpm} BPM',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: _bpmColor(
                                                hr.healthStatus))),
                                    Text(
                                      '${hr.timestamp.day}/${hr.timestamp.month}/${hr.timestamp.year}  '
                                      '${hr.timestamp.hour}:${hr.timestamp.minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade400),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _bpmColor(hr.healthStatus)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  hr.healthStatus,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _bpmColor(hr.healthStatus)),
                                ),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}