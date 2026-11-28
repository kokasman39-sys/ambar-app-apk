import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

class DashboardScreen extends StatefulWidget {
  final String warehouseName;
  const DashboardScreen({super.key, required this.warehouseName});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final data = await DatabaseHelper.instance.getSummaryStats();
    if (mounted) {
      setState(() {
        _summary = data;
        _loading = false;
      });
    }
  }

  Future<void> _openMovementForm(String type) async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MovementFormSheet(type: type),
    );
    if (added == true) _loadSummary();
  }

  void _openWindowDetail(String windowType) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _WindowDetailPage(windowType: windowType)),
    );
    _loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    final counts = _summary?['counts'] as Map<String, dynamic>? ?? {};
    final latestIn = _summary?['latest_in'] as MovementRecord?;
    final latestOut = _summary?['latest_out'] as MovementRecord?;
    final latestInitial = _summary?['latest_initial'] as MovementRecord?;
    final latestAny = _summary?['latest_any'] as MovementRecord?;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.warehouseName),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadSummary),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSummary,
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  // 1-كۆزنەك: ئامبارغا كىرگەن
                  _FourWindowCard(
                    title: '1. ئامبارغا كىرگەن ماللار',
                    countText: '${counts['total_in'] ?? 0} دانە',
                    smallInfo: latestIn != null
                        ? latestIn.summarySentence
                        : 'تېخى ئامبارغا مال كىرمىدى. «+ كىرگۈزۈش» نى بېسىپ قوشۇڭ.',
                    icon: Icons.arrow_downward_rounded,
                    color: Colors.green.shade700,
                    bgColor: Colors.green.shade50,
                    actionLabel: '+ كىرگۈزۈش',
                    onAction: () => _openMovementForm('IN'),
                    onTapCard: () => _openWindowDetail('IN'),
                  ),
                  const SizedBox(height: 12),

                  // 2-كۆزنەك: ئامباردىن چىققان
                  _FourWindowCard(
                    title: '2. ئامباردىن چىققان ماللار',
                    countText: '${counts['total_out'] ?? 0} دانە',
                    smallInfo: latestOut != null
                        ? latestOut.summarySentence
                        : 'تېخى ئامباردىن مال چىقمىدى. «- چىقىرىش» نى بېسىپ خاتىرىلەڭ.',
                    icon: Icons.arrow_upward_rounded,
                    color: Colors.red.shade700,
                    bgColor: Colors.red.shade50,
                    actionLabel: '- چىقىرىش',
                    onAction: () => _openMovementForm('OUT'),
                    onTapCard: () => _openWindowDetail('OUT'),
                  ),
                  const SizedBox(height: 12),

                  // 3-كۆزنەك: ھازىر نەق بار ماللار
                  _FourWindowCard(
                    title: '3. ھازىر نەق بار ماللار',
                    countText: '${counts['total_current'] ?? 0} دانە (${counts['product_count'] ?? 0} تۈر)',
                    smallInfo: latestAny != null
                        ? 'ئاخىرقى ھەرىكەت: ${latestAny.summarySentence}'
                        : 'ئامباردا ھازىرچە مال يوق.',
                    icon: Icons.inventory_2_rounded,
                    color: Colors.teal.shade800,
                    bgColor: Colors.teal.shade50,
                    actionLabel: 'تەپسىلاتى',
                    onAction: () => _openWindowDetail('CURRENT'),
                    onTapCard: () => _openWindowDetail('CURRENT'),
                  ),
                  const SizedBox(height: 12),

                  // 4-كۆزنەك: ئەسلى بار بولغان ماللار
                  _FourWindowCard(
                    title: '4. ئەسلى بار بولغان ماللار',
                    countText: '${counts['total_initial'] ?? 0} دانە',
                    smallInfo: latestInitial != null
                        ? latestInitial.summarySentence
                        : 'دەسلەپكى بار ماللارنى «+ ئەسلى مال» دىن تىزىملاڭ.',
                    icon: Icons.home_work_rounded,
                    color: Colors.amber.shade900,
                    bgColor: Colors.amber.shade50,
                    actionLabel: '+ ئەسلى مال',
                    onAction: () => _openMovementForm('INITIAL'),
                    onTapCard: () => _openWindowDetail('INITIAL'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _FourWindowCard extends StatelessWidget {
  final String title;
  final String countText;
  final String smallInfo;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback onTapCard;

  const _FourWindowCard({
    required this.title,
    required this.countText,
    required this.smallInfo,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.actionLabel,
    required this.onAction,
    required this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: bgColor,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withAlpha(80)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTapCard,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color,
                    child: Icon(icon, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                        const SizedBox(height: 2),
                        Text(countText, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: color),
                    onPressed: onAction,
                    child: Text(actionLabel, style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                smallInfo,
                style: const TextStyle(fontSize: 12.5, color: Colors.black87, height: 1.4),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'بارلىق تىزىملىكنى كۆرۈش ئۈچۈن بېسىڭ ➔',
                  style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ھەر بىر كۆزنەكنىڭ تولۇق تىزىملىك ۋە ھېسابلاش بېتى
class _WindowDetailPage extends StatefulWidget {
  final String windowType; // 'IN', 'OUT', 'CURRENT', 'INITIAL'
  const _WindowDetailPage({required this.windowType});

  @override
  State<_WindowDetailPage> createState() => _WindowDetailPageState();
}

class _WindowDetailPageState extends State<_WindowDetailPage> {
  List<MovementRecord> _movements = [];
  List<ProductRecord> _products = [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.windowType == 'CURRENT') {
      final prods = await DatabaseHelper.instance.getAllProducts(query: _search);
      if (mounted) setState(() { _products = prods; _loading = false; });
    } else {
      final movs = await DatabaseHelper.instance.getMovements(type: widget.windowType);
      if (mounted) setState(() { _movements = movs; _loading = false; });
    }
  }

  String get _pageTitle {
    switch (widget.windowType) {
      case 'IN':
        return 'ئامبارغا كىرگەن ماللار';
      case 'OUT':
        return 'ئامباردىن چىققان ماللار';
      case 'INITIAL':
        return 'ئەسلى بار بولغان ماللار';
      default:
        return 'ھازىر نەق بار ماللار';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredMovements = _search.trim().isEmpty
        ? _movements
        : _movements.where((m) =>
            m.productName.contains(_search.trim()) ||
            m.giver.contains(_search.trim()) ||
            m.receiver.contains(_search.trim())).toList();

    return Scaffold(
      appBar: AppBar(title: Text(_pageTitle)),
      floatingActionButton: widget.windowType == 'CURRENT'
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                final ok = await showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => _MovementFormSheet(type: widget.windowType),
                );
                if (ok == true) _load();
              },
              icon: Icon(widget.windowType == 'OUT' ? Icons.remove : Icons.add),
              label: Text(widget.windowType == 'OUT' ? 'چىقىرىش' : 'يېڭى قوشۇش'),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'مال نامى ياكى كىشى ئىسمى بويىچە ئىزدەش...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) {
                _search = v;
                if (widget.windowType == 'CURRENT') {
                  _load();
                } else {
                  setState(() {});
                }
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : widget.windowType == 'CURRENT'
                    ? _buildCurrentProductsList()
                    : _buildMovementsList(filteredMovements),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentProductsList() {
    if (_products.isEmpty) {
      return const Center(child: Text('ھازىر ئامباردا ھېچقانداق مال يوق.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 40, left: 12, right: 12),
      itemCount: _products.length,
      itemBuilder: (ctx, i) {
        final p = _products[i];
        return Card(
          child: ListTile(
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'ئەسلى بارى: ${p.initialQty} | كىرگەن: +${p.inQty} | چىققان: -${p.outQty}\n'
                'ئاخىرقى يېڭىلانغان ۋاقتى: ${p.updatedAt}',
                style: const TextStyle(fontSize: 12, height: 1.4),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: p.currentQty > 0 ? Colors.teal.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.currentQty > 0 ? Colors.teal : Colors.red),
              ),
              child: Text(
                '${p.currentQty} ${p.unit}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: p.currentQty > 0 ? Colors.teal.shade900 : Colors.red.shade900,
                ),
              ),
            ),
            onTap: () => _showProductHistory(p),
          ),
        );
      },
    );
  }

  Future<void> _showProductHistory(ProductRecord p) async {
    final hist = await DatabaseHelper.instance.getMovements(productId: p.id);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, ctrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '«${p.name}» نىڭ بارلىق كىرىش-چىقىم خاتىرىسى (نەق بار: ${p.currentQty} ${p.unit})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                itemCount: hist.length,
                itemBuilder: (_, idx) {
                  final m = hist[idx];
                  return ListTile(
                    dense: true,
                    title: Text(m.summarySentence, style: const TextStyle(fontSize: 12.5)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovementsList(List<MovementRecord> list) {
    if (list.isEmpty) {
      return const Center(child: Text('تېخى ھېچقانداق خاتىرە يوق.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, left: 12, right: 12),
      itemCount: list.length,
      itemBuilder: (ctx, i) {
        final m = list[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(m.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      '${m.type == 'OUT' ? '-' : '+'}${m.quantity} ${m.unit}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: m.type == 'OUT' ? Colors.red.shade700 : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'تاپشۇرۇپ بەرگۈچى: ${m.giver}   |   تاپشۇرۇپ ئالغۇچى: ${m.receiver}',
                  style: const TextStyle(fontSize: 12.5, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  m.summarySentence,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade800, height: 1.4),
                ),
                if (m.note != null && m.note!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('ئىزاھات: ${m.note}', style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// كىرىش / چىقىش / ئەسلى مال قوشۇش كۆزنىكى
class _MovementFormSheet extends StatefulWidget {
  final String type; // 'IN', 'OUT', 'INITIAL'
  const _MovementFormSheet({required this.type});

  @override
  State<_MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends State<_MovementFormSheet> {
  final _nameCtrl = TextEditingController();
  final _unitCtrl = TextEditingController(text: 'دانە');
  final _qtyCtrl = TextEditingController();
  final _giverCtrl = TextEditingController();
  final _receiverCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  DateTime _selectedTime = DateTime.now();
  List<ProductRecord> _existingProducts = [];
  ProductRecord? _selectedProduct;
  final _fmt = DateFormat('yyyy-MM-dd HH:mm');

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final list = await DatabaseHelper.instance.getAllProducts();
    if (mounted) {
      setState(() {
        _existingProducts = widget.type == 'OUT'
            ? list.where((p) => p.currentQty > 0).toList()
            : list;
      });
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedTime),
    );
    if (time == null) return;
    setState(() {
      _selectedTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    final prodName = widget.type == 'OUT' ? (_selectedProduct?.name ?? '') : _nameCtrl.text;
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;

    try {
      await DatabaseHelper.instance.addMovement(
        type: widget.type,
        productName: prodName,
        unit: _unitCtrl.text,
        quantity: qty,
        giver: _giverCtrl.text,
        receiver: _receiverCtrl.text,
        eventTime: _fmt.format(_selectedTime),
        note: _noteCtrl.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == 'IN'
        ? 'ئامبارغا مال كىرگۈزۈش'
        : widget.type == 'OUT'
            ? 'ئامباردىن مال چىقىرىش'
            : 'ئەسلى بار مالنى تىزىملاش';

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            if (widget.type == 'OUT')
              DropdownButtonFormField<ProductRecord>(
                value: _selectedProduct,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'چىقىرىدىغان مالنى تاللاڭ *', border: OutlineInputBorder()),
                items: _existingProducts
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text('${p.name} (نەق بارى: ${p.currentQty} ${p.unit})'),
                        ))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedProduct = v;
                    if (v != null) _unitCtrl.text = v.unit;
                  });
                },
              )
            else ...[
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'تاۋار (مال) نامى *', border: OutlineInputBorder()),
              ),
              if (_existingProducts.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: _existingProducts.take(6).map((p) {
                    return ActionChip(
                      label: Text('${p.name} (${p.currentQty})', style: const TextStyle(fontSize: 11)),
                      onPressed: () {
                        _nameCtrl.text = p.name;
                        _unitCtrl.text = p.unit;
                      },
                    );
                  }).toList(),
                ),
              ],
            ],

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سانى (مىقدارى) *', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _unitCtrl,
                    enabled: widget.type != 'OUT',
                    decoration: const InputDecoration(labelText: 'بىرلىكى', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _giverCtrl,
                    decoration: const InputDecoration(labelText: 'تاپشۇرۇپ بەرگۈچى *', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _receiverCtrl,
                    decoration: const InputDecoration(labelText: 'تاپشۇرۇپ ئالغۇچى *', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDateTime,
              icon: const Icon(Icons.access_time),
              label: Text('ۋاقتى: ${_fmt.format(_selectedTime)} (ئۆزگەرتىش)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(labelText: 'ئىزاھات (ئىختىيارىي)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: const Text('ساقلاش ۋە ھېسابلاش'),
            ),
          ],
        ),
      ),
    );
  }
}
