import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddAppointmentScreen extends StatefulWidget {
  final String babyId;
  const AddAppointmentScreen({super.key, required this.babyId});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _loc = TextEditingController();
  DateTime _d = DateTime.now();
  TimeOfDay _t = TimeOfDay.now();
  String _type = 'general';

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      String dateStr = "${DateFormat('dd.MM.yyyy').format(_d)} • ${_t.format(context)}";
      await FirebaseFirestore.instance.collection('babies').doc(widget.babyId).collection('appointments').add({
        'title': _title.text,
        'location': _loc.text,
        'date': dateStr,
        'type': _type,
        'status': 'planlandi',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(title: const Text("Yeni Randevu"), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField(_title, "Başlık (Örn: 6 Ay Aşısı)", Icons.edit),
              const SizedBox(height: 15),
              _buildField(_loc, "Yer (Örn: Acıbadem Hastanesi)", Icons.location_on),
              const SizedBox(height: 15),
              _buildDropdown(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildTile("Tarih", DateFormat('dd.MM.yyyy').format(_d), Icons.calendar_month, () async {
                    DateTime? p = await showDatePicker(context: context, initialDate: _d, firstDate: DateTime.now(), lastDate: DateTime(2030));
                    if (p != null) setState(() => _d = p);
                  })),
                  const SizedBox(width: 15),
                  Expanded(child: _buildTile("Saat", _t.format(context), Icons.schedule, () async {
                    TimeOfDay? p = await showTimePicker(context: context, initialTime: _t);
                    if (p != null) setState(() => _t = p);
                  })),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8A9E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("KAYDET", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController c, String l, IconData i) {
    return TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: l, prefixIcon: Icon(i, color: Color(0xFFFF8A9E)), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
      validator: (v) => v!.isEmpty ? "Boş bırakılamaz" : null,
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: DropdownButton<String>(
        value: _type,
        isExpanded: true,
        underline: Container(),
        items: const [
          DropdownMenuItem(value: 'vaccine', child: Text("Aşı")),
          DropdownMenuItem(value: 'eye', child: Text("Göz Muayenesi")),
          DropdownMenuItem(value: 'general', child: Text("Genel Kontrol")),
        ],
        onChanged: (v) => setState(() => _type = v!),
      ),
    );
  }

  Widget _buildTile(String l, String v, IconData i, VoidCallback t) {
    return InkWell(
      onTap: t,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Column(children: [Icon(i, color: Color(0xFFFF8A9E)), Text(l, style: TextStyle(fontSize: 12, color: Colors.grey)), Text(v, style: TextStyle(fontWeight: FontWeight.bold))]),
      ),
    );
  }
}