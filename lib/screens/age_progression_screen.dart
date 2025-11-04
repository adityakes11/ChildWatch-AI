import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AgeProgressionScreen extends StatefulWidget {
  const AgeProgressionScreen({super.key});

  @override
  State<AgeProgressionScreen> createState() => _AgeProgressionScreenState();
}

class _AgeProgressionScreenState extends State<AgeProgressionScreen> {
  File? _childImage;
  bool _isProcessing = false;
  File? _predictedImage;

  final TextEditingController _missingAgeController = TextEditingController();
  final TextEditingController _currentAgeController = TextEditingController();

  Future<void> _pickImage() async {
    final pickedFile =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _childImage = File(pickedFile.path));
    }
  }

  void _startPrediction() {
    if (_childImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please upload a child photo first."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_missingAgeController.text.isEmpty ||
        _currentAgeController.text.isEmpty ||
        int.tryParse(_missingAgeController.text) == null ||
        int.tryParse(_currentAgeController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter valid ages."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    int missingAge = int.parse(_missingAgeController.text);
    int currentAge = int.parse(_currentAgeController.text);

    if (currentAge <= missingAge) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Current age must be greater than missing age."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    int yearsPassed = currentAge - missingAge;

    setState(() => _isProcessing = true);

    // Simulate AI processing
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _isProcessing = false;
        _predictedImage = _childImage; // simulated result
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Generated age progression (+$yearsPassed years)!"),
          backgroundColor: Colors.green,
        ),
      );
    });
  }

  @override
  void dispose() {
    _missingAgeController.dispose();
    _currentAgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Age Progression AI",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Upload Section
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Upload Child’s Photo",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _childImage == null
                      ? Column(
                    children: const [
                      Icon(Icons.image_outlined,
                          size: 80, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        "No image selected",
                        style:
                        TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  )
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _childImage!,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.upload),
                    label: const Text("Upload Photo"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Missing Age Input
                  TextField(
                    controller: _missingAgeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Age When Child Went Missing",
                      prefixIcon:
                      const Icon(Icons.cake_outlined, color: Colors.redAccent),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                        const BorderSide(color: Colors.redAccent, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Current Age Input
                  TextField(
                    controller: _currentAgeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Current Age of the Child",
                      prefixIcon:
                      const Icon(Icons.person_outline, color: Colors.redAccent),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                        const BorderSide(color: Colors.redAccent, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Predict Button
            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _startPrediction,
              icon: _isProcessing
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
                  : const Icon(Icons.auto_fix_high),
              label: Text(
                _isProcessing
                    ? "Processing..."
                    : "Generate Age Progression",
                style: const TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 4,
              ),
            ),

            const SizedBox(height: 30),

            // Prediction Output
            if (_predictedImage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Predicted Appearance (Age: ${_currentAgeController.text})",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _predictedImage!,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "This visualization simulates how the child might look after "
                          "${int.tryParse(_currentAgeController.text) != null && int.tryParse(_missingAgeController.text) != null ? int.parse(_currentAgeController.text) - int.parse(_missingAgeController.text) : 0} "
                          "years of progression.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}