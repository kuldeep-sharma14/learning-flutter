import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screenshot/screenshot.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PosterEditorScreen extends StatefulWidget {
  final String imagePath;

  const PosterEditorScreen({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<PosterEditorScreen> createState() => _PosterEditorScreenState();
}

class _PosterEditorScreenState extends State<PosterEditorScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  File? _selectedImage;

  Offset _imagePosition = const Offset(100, 150);
  double _imageScale = 1.0;
  double _previousScale = 1.0;
  Offset _previousPosition = Offset.zero;

  /// Pick image from gallery
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imageScale = 1.0;
        _imagePosition = const Offset(100, 150);
      });
    }
  }

  /// Save final poster to gallery
  Future<void> _downloadPoster() async {
    final permission = await Permission.storage.request();
    if (!permission.isGranted) {
      Fluttertoast.showToast(msg: 'Storage permission denied.');
      return;
    }

    final image = await _screenshotController.capture(delay: const Duration(milliseconds: 10));
    if (image == null) return;

    final result = await ImageGallerySaverPlus.saveImage(
      image,
      quality: 90,
      name: "poster_${DateTime.now().millisecondsSinceEpoch}",
    );

    if (result['isSuccess']) {
      Fluttertoast.showToast(msg: "Poster saved to gallery! 🎉");
    } else {
      Fluttertoast.showToast(msg: "Failed to save poster.");
    }
  }

  void _removeSelectedImage() {
    setState(() => _selectedImage = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Poster Maker",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        elevation: 4,
        shadowColor: Colors.deepPurple.withOpacity(0.3),
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Screenshot(
                controller: _screenshotController,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Base poster background
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        widget.imagePath,
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width * 0.9,
                      ),
                    ),

                    // Movable + scalable image overlay
                    if (_selectedImage != null)
                      GestureDetector(
                        onScaleStart: (details) {
                          _previousScale = _imageScale;
                          _previousPosition = details.focalPoint;
                        },
                        onScaleUpdate: (details) {
                          setState(() {
                            _imageScale = (_previousScale * details.scale).clamp(0.5, 3.0);
                            _imagePosition += details.focalPoint - _previousPosition;
                            _previousPosition = details.focalPoint;
                          });
                        },
                        child: Transform.translate(
                          offset: _imagePosition,
                          child: Transform.scale(
                            scale: _imageScale,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    _selectedImage!,
                                    width: 150,
                                    height: 150,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: -12,
                                  right: -12,
                                  child: GestureDetector(
                                    onTap: _removeSelectedImage,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.redAccent,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close,
                                          size: 18, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2)),
              ],
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: Icons.add_photo_alternate_outlined,
                  label: "Add Image",
                  color: Colors.deepPurpleAccent,
                  onTap: _pickImage,
                ),
                _buildActionButton(
                  icon: Icons.download_rounded,
                  label: "Save Poster",
                  color: Colors.green,
                  onTap: _downloadPoster,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 24),
      label: Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
}
