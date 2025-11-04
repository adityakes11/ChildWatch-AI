import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'face_match_processing_screen.dart';
import 'location_picker_screen.dart';

class ReportMissingChildScreen extends StatefulWidget {
  const ReportMissingChildScreen({super.key});

  @override
  State<ReportMissingChildScreen> createState() => _ReportMissingChildScreenState();
}

class _ReportMissingChildScreenState extends State<ReportMissingChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  File? _childPhoto;
  File? _cctvVideo;

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (pickedFile != null) setState(() => _childPhoto = File(pickedFile.path));
  }

  Future<void> _pickVideo() async {
    final pickedFile = await _picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _cctvVideo = File(pickedFile.path));
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_childPhoto == null || _cctvVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload both photo and CCTV video')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FaceMatchProcessingScreen(
          imageFile: _childPhoto!,
          videoFile: _cctvVideo!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEAEA),
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text("Report Missing Child"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel("Child's Name"),
              _buildTextField(_nameController, "Enter full name", Icons.person),
              _buildLabel("Age"),
              _buildTextField(_ageController, "Enter age", Icons.cake, keyboard: TextInputType.number),
              _buildLabel("Last Seen Location"),
              GestureDetector(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LocationPickerScreen(),
                    ),
                  );

                  if (result != null && result['address'] != null) {
                    setState(() {
                      _locationController.text = result['address'];
                    });
                  }
                },
                child: AbsorbPointer(
                  child: _buildTextField(
                    _locationController,
                    "Tap to pick location on map",
                    Icons.location_on,
                  ),
                ),
              ),

              _buildLabel("Contact Number"),
              _buildTextField(_contactController, "Enter phone", Icons.phone, keyboard: TextInputType.phone),

              const SizedBox(height: 20),
              _buildLabel("Child Photo"),
              _uploadSection(_childPhoto, _pickImage, Icons.photo_library, "Tap to upload child photo"),

              const SizedBox(height: 20),
              _buildLabel("CCTV Footage"),
              _uploadSection(_cctvVideo, _pickVideo, Icons.videocam, "Tap to upload CCTV video", isVideo: true),

              const SizedBox(height: 40),
              Center(
                child: ElevatedButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.send),
                  label: const Text("Send Report"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(text,
        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
  );

  Widget _buildTextField(TextEditingController c, String hint, IconData i, {TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: c,
      validator: (v) => v == null || v.isEmpty ? "Please fill this field" : null,
      keyboardType: keyboard,
      decoration: InputDecoration(
        prefixIcon: Icon(i, color: Colors.redAccent),
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _uploadSection(File? f, VoidCallback pick, IconData icon, String text, {bool isVideo = false}) {
    return GestureDetector(
      onTap: pick,
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: f == null
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 50, color: Colors.redAccent),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500))
        ])
            : Stack(children: [
          if (!isVideo)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(f, width: double.infinity, height: 160, fit: BoxFit.cover),
            )
          else
            const Center(
                child: Icon(Icons.play_circle_fill, color: Colors.redAccent, size: 60)),
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Container(
              alignment: Alignment.center,
              color: Colors.black54,
              padding: const EdgeInsets.all(8),
              child: const Text("Tap to change", style: TextStyle(color: Colors.white)),
            ),
          )
        ]),
      ),
    );
  }
}
