import 'package:flutter/material.dart';
import 'api_service.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  const DashboardScreen({Key? key, required this.username}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _actionController = TextEditingController();
  final TextEditingController _appController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _records = [];
  List<dynamic> _filteredRecords = [];
  String _selectedAppFilter = 'الكل';
  bool _isLoading = false;
  bool _showAnalytics = true;

  @override
  void initState() {
    super.initState();
    _fetchRecords();
  }

  Future<void> _fetchRecords() async {
    setState(() => _isLoading = true);
    try {
      final records = await ApiService.getRecords();
      setState(() {
        _records = records;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('تعذر الاتصال بالسيرفر', Colors.red);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    _filteredRecords = _records.where((r) {
      final action = r['action'].toString().toLowerCase();
      final app = r['app'].toString();
      final matchesApp = _selectedAppFilter == 'الكل' || app == _selectedAppFilter;
      final matchesQuery = query.isEmpty ||
          action.contains(query) ||
          app.toLowerCase().contains(query);
      return matchesApp && matchesQuery;
    }).toList();
  }

  Future<void> _saveRecord() async {
    final action = _actionController.text.trim();
    final app = _appController.text.trim();

    if (action.isEmpty || app.isEmpty) {
      _showSnackBar('يرجى إدخال اسم الإجراء والتطبيق', Colors.orange);
      return;
    }

    try {
      final success = await ApiService.saveRecord(
        action: action,
        app: app,
        user: widget.username,
      );

      if (success) {
        _actionController.clear();
        _appController.clear();
        _showSnackBar('تم الحفظ بنجاح في السحابة', Colors.green);
        _fetchRecords();
      } else {
        _showSnackBar('فشل حفظ السجل', Colors.red);
      }
    } catch (e) {
      _showSnackBar('خطأ في الاتصال: $e', Colors.red);
    }
  }

  Future<void> _deleteRecord(int id) async {
    try {
      final success = await ApiService.deleteRecord(id);
      if (success) {
        _showSnackBar('تم الحذف بنجاح', Colors.green);
        _fetchRecords();
      } else {
        _showSnackBar('فشل حذف السجل', Colors.red);
      }
    } catch (e) {
      _showSnackBar('خطأ في الاتصال: $e', Colors.red);
    }
  }

  Future<void> _importBackup() async {
    final result = await ApiService.importBackup();
    if (result['success'] == true) {
      _showSnackBar(result['message'], Colors.green);
      _fetchRecords();
    } else {
      _showSnackBar(result['message'], Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  // حساب إحصائيات التحليل المرئي
  Map<String, int> _getAppDistribution() {
    final Map<String, int> counts = {};
    for (var r in _records) {
      final app = r['app'].toString();
      counts[app] = (counts[app] ?? 0) + 1;
    }
    return counts;
  }

  String _getTopApp() {
    if (_records.isEmpty) return '—';
    final dist = _getAppDistribution();
    final sorted = dist.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }

  String _getLastActivityTime() {
    if (_records.isEmpty) return '—';
    final created = _records.first['created_at'].toString();
    final parts = created.split(' ');
    return parts.length > 1 ? parts[1] : created;
  }

  String _getPeakDay() {
    if (_records.isEmpty) return 'لا توجد بيانات';
    final Map<String, int> dayCounts = {};
    for (var r in _records) {
      final datePart = r['created_at'].toString().split(' ').first;
      dayCounts[datePart] = (dayCounts[datePart] ?? 0) + 1;
    }
    final sorted = dayCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return '${sorted.first.key} (${sorted.first.value} نشاط)';
  }

  Widget _buildStatCard(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard() {
    if (_records.isEmpty) return const SizedBox.shrink();
    final dist = _getAppDistribution();
    final sortedApps = dist.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = _records.length;
    final colors = [Colors.indigo, Colors.teal, Colors.deepOrange, Colors.purple, Colors.blueGrey];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.bar_chart, color: Colors.indigo),
                    SizedBox(width: 8),
                    Text(
                      'التحليلات المرئية لتوزيع النشاط',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'ذروة النشاط: ${_getPeakDay()}',
                    style: const TextStyle(fontSize: 12, color: Colors.indigo, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...List.generate(sortedApps.length, (i) {
              final entry = sortedApps[i];
              final ratio = entry.value / total;
              final pct = (ratio * 100).toStringAsFixed(1);
              final barColor = colors[i % colors.length];

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${entry.value} سجل ($pct%)',
                            style: TextStyle(fontSize: 12, color: barColor, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appNames = ['الكل', ..._getAppDistribution().keys];

    return Scaffold(
      appBar: AppBar(
        title: Text('Nexus Omni Dashboard — مرحباً: ${widget.username}'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_showAnalytics ? Icons.analytics : Icons.analytics_outlined),
            tooltip: 'إظهار/إخفاء التحليلات',
            onPressed: () => setState(() => _showAnalytics = !_showAnalytics),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // بطاقات الإحصائيات السريعة
            Row(
              children: [
                _buildStatCard(Icons.list_alt, '${_records.length}', 'إجمالي السجلات', Colors.indigo),
                const SizedBox(width: 8),
                _buildStatCard(Icons.star, _getTopApp(), 'الأكثر نشاطاً', Colors.teal),
                const SizedBox(width: 8),
                _buildStatCard(Icons.access_time, _getLastActivityTime(), 'آخر نشاط', Colors.deepOrange),
              ],
            ),
            const SizedBox(height: 12),

            // بطاقة التحليلات المرئية (Progress Bars + Peak Day)
            if (_showAnalytics) ...[
              _buildAnalyticsCard(),
              const SizedBox(height: 12),
            ],

            // بطاقة إدخال البيانات
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _actionController,
                      decoration: const InputDecoration(
                        labelText: 'اسم الإجراء (Action)',
                        prefixIcon: Icon(Icons.bolt),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _appController,
                      decoration: const InputDecoration(
                        labelText: 'اسم التطبيق أو المكون (App)',
                        prefixIcon: Icon(Icons.apps),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveRecord,
                        icon: const Icon(Icons.cloud_upload),
                        label: const Text('حفظ البيانات مع الختم الزمني في السحابة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // أزرار التحكم والتصدير
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _fetchRecords,
                    icon: const Icon(Icons.refresh),
                    label: const Text('جلب السجلات'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    await ApiService.exportBackup();
                    _showSnackBar('تم تصدير النسخة الاحتياطية (JSON)', Colors.teal);
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('تصدير JSON'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _importBackup,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('استيراد JSON'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // البحث الفوري
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() => _applyFilters()),
              decoration: const InputDecoration(
                hintText: 'بحث فوري في السجلات...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 10),

            // أزرار الفلترة السريعة حسب التطبيق
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: appNames.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final name = appNames[index];
                  final isSelected = _selectedAppFilter == name;
                  return ChoiceChip(
                    label: Text(name),
                    selected: isSelected,
                    selectedColor: Colors.indigo,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
                    onSelected: (_) {
                      setState(() {
                        _selectedAppFilter = name;
                        _applyFilters();
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                '(Activity Log) سجل النشاط الزمني:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),

            // قائمة السجلات
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRecords.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text('لا توجد سجلات مطابقة', style: TextStyle(color: Colors.grey)),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredRecords.length,
                        itemBuilder: (context, index) {
                          final record = _filteredRecords[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            elevation: 2,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.indigo,
                                child: Text('${record['id']}',
                                    style: const TextStyle(color: Colors.white)),
                              ),
                              title: Text('الإجراء: ${record['action']}'),
                              subtitle: Text(
                                  'المستخدم: ${record['user']} | التطبيق: ${record['app']}\nالإنشاء: ${record['created_at']}'),
                              isThreeLine: true,
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteRecord(record['id']),
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }
}
