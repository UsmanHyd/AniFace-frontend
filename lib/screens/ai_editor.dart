import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../providers/theme_provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../widgets/image_selector.dart';

class AIEditor extends StatefulWidget {
  const AIEditor({super.key});

  @override
  State<AIEditor> createState() => _AIEditorState();
}

class _AIEditorState extends State<AIEditor> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  File? _selectedImage;
  bool _showCustomization = false;
  final ImagePicker _picker = ImagePicker();

  // Customization options
  String _selectedGender = 'Male';
  String _selectedAgeType = 'Adult';
  String _selectedArtStyle = 'Modern Anime';
  String _selectedHairStyle = 'Long';
  String _selectedHairColor = 'Black';
  String _selectedEyeColor = 'Brown';
  String _selectedExpression = 'Happy';
  String _selectedClothing = 'Casual Outfit';
  String _selectedBackground = 'None / White';
  List<String> _selectedAccessories = [];
  List<String> _selectedEffects = [];

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _slideController.forward();

    // Restore image selection and direct camera/gallery access
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as String?;
      if (args != null) {
        if (args == 'camera') {
          _pickFromCamera();
        } else if (args == 'gallery') {
          _pickFromGallery();
        }
      }
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                themeProvider.isDarkMode
                    ? [const Color(0xFF0F0F23), const Color(0xFF1A1B2E)]
                    : [const Color(0xFF667eea), const Color(0xFF764ba2)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child:
                      _selectedImage == null
                          ? ImageSelectorWidget(
                            onImageSelected: (image) {
                              setState(() => _selectedImage = image);
                            },
                            title: "AI Editor",
                            description:
                                "Upload your photo and customize every detail of your anime transformation",
                            icon: Icons.auto_fix_high,
                            iconColor: Colors.white,
                            iconSize: 50,
                            showWarning: true,
                            warningText:
                                "Please add a picture to start editing!",
                          )
                          : _showCustomization
                          ? _buildCustomizationPanel()
                          : _buildImagePreview(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            _selectedImage == null
                ? "AI Editor - Select Image"
                : _showCustomization
                ? "Customize Your Avatar"
                : "Preview Image",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required List<Color> gradient,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  color: Colors.white,
                  child:
                      _selectedImage != null
                          ? Image.file(_selectedImage!, fit: BoxFit.cover)
                          : Container(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Image validated! Ready for AI customization.",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _showCustomization = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF667eea),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Next - Customize Avatar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizationPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Preview Image
          Container(
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child:
                  _selectedImage != null
                      ? Image.file(_selectedImage!, fit: BoxFit.cover)
                      : Container(),
            ),
          ),

          const SizedBox(height: 20),

          // Customization Options
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    title: "👤 Character Identity",
                    children: [
                      _buildDropdown(
                        label: "Gender",
                        value: _selectedGender,
                        items: ['Male', 'Female', 'Other / Non-binary'],
                        onChanged:
                            (value) => setState(() => _selectedGender = value!),
                      ),
                      _buildDropdown(
                        label: "Age Type",
                        value: _selectedAgeType,
                        items: ['Child', 'Teen', 'Adult', 'Elderly'],
                        onChanged:
                            (value) =>
                                setState(() => _selectedAgeType = value!),
                      ),
                    ],
                  ),

                  _buildSection(
                    title: "🧑🏻‍🎨 Art Style",
                    children: [
                      _buildDropdown(
                        label: "Style",
                        value: _selectedArtStyle,
                        items: [
                          'Modern Anime',
                          'Ghibli Style',
                          'Cyberpunk Anime',
                          'Black & White Manga',
                          'Fantasy Illustration',
                          'Retro 90s Anime',
                        ],
                        onChanged:
                            (value) =>
                                setState(() => _selectedArtStyle = value!),
                      ),
                    ],
                  ),

                  _buildSection(
                    title: "😀 Face Features",
                    children: [
                      _buildDropdown(
                        label: "Hair Style",
                        value: _selectedHairStyle,
                        items: ['Long', 'Short', 'Ponytail', 'Spiky', 'Curly'],
                        onChanged:
                            (value) =>
                                setState(() => _selectedHairStyle = value!),
                      ),
                      _buildDropdown(
                        label: "Hair Color",
                        value: _selectedHairColor,
                        items: [
                          'Black',
                          'Blonde',
                          'Pink',
                          'Red',
                          'Blue',
                          'White',
                          'Gradient',
                        ],
                        onChanged:
                            (value) =>
                                setState(() => _selectedHairColor = value!),
                      ),
                      _buildDropdown(
                        label: "Eye Color",
                        value: _selectedEyeColor,
                        items: ['Brown', 'Blue', 'Green', 'Red', 'Purple'],
                        onChanged:
                            (value) =>
                                setState(() => _selectedEyeColor = value!),
                      ),
                      _buildDropdown(
                        label: "Expression",
                        value: _selectedExpression,
                        items: ['Happy', 'Sad', 'Angry', 'Calm', 'Smirking'],
                        onChanged:
                            (value) =>
                                setState(() => _selectedExpression = value!),
                      ),
                    ],
                  ),

                  _buildSection(
                    title: "👕 Clothing Style",
                    children: [
                      _buildDropdown(
                        label: "Outfit",
                        value: _selectedClothing,
                        items: [
                          'Casual Outfit',
                          'School Uniform',
                          'Business Attire',
                          'Kimono / Traditional Japanese',
                          'Sci-Fi Suit / Cyber Armor',
                          'Magical Girl / Hero Outfit',
                        ],
                        onChanged:
                            (value) =>
                                setState(() => _selectedClothing = value!),
                      ),
                    ],
                  ),

                  _buildSection(
                    title: "🖼️ Background Style",
                    children: [
                      _buildDropdown(
                        label: "Background",
                        value: _selectedBackground,
                        items: [
                          'None / White',
                          'Anime Classroom',
                          'Sakura Garden',
                          'City at Night',
                          'Futuristic City',
                          'Forest / Nature',
                          'Fantasy World',
                        ],
                        onChanged:
                            (value) =>
                                setState(() => _selectedBackground = value!),
                      ),
                    ],
                  ),

                  _buildSection(
                    title: "🧩 Optional Accessories",
                    children: [
                      _buildCheckboxList(
                        items: [
                          'Glasses',
                          'Headphones',
                          'Cat Ears',
                          'Sword / Weapon',
                          'Pet Companion',
                        ],
                        selectedItems: _selectedAccessories,
                        onChanged:
                            (items) =>
                                setState(() => _selectedAccessories = items),
                      ),
                    ],
                  ),

                  _buildSection(
                    title: "🎨 Special Effects",
                    children: [
                      _buildCheckboxList(
                        items: [
                          'Add Glow / Neon Lighting',
                          'Manga Screentone Overlay',
                          'Soft Blush Filter',
                          'Motion Blur',
                          'Light FX',
                        ],
                        selectedItems: _selectedEffects,
                        onChanged:
                            (items) => setState(() => _selectedEffects = items),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Generate Button
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _generateAvatar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF667eea),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Generate Avatar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                onChanged: onChanged,
                dropdownColor: const Color(0xFF1A1B2E),
                style: const TextStyle(color: Colors.white),
                items:
                    items.map((String item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxList({
    required List<String> items,
    required List<String> selectedItems,
    required ValueChanged<List<String>> onChanged,
  }) {
    return Column(
      children:
          items.map((item) {
            final isSelected = selectedItems.contains(item);
            return CheckboxListTile(
              title: Text(
                item,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
              value: isSelected,
              onChanged: (bool? value) {
                final newList = List<String>.from(selectedItems);
                if (value == true) {
                  newList.add(item);
                } else {
                  newList.remove(item);
                }
                onChanged(newList);
              },
              activeColor: const Color(0xFF667eea),
              checkColor: Colors.white,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            );
          }).toList(),
    );
  }

  void _pickFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      HapticFeedback.lightImpact();
    } else {}
  }

  void _pickFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      HapticFeedback.lightImpact();
    } else {}
  }

  void _generateAvatar() {
    final appState = Provider.of<AppState>(context, listen: false);
    appState.setSelectedImage(_selectedImage);
    appState.setSelectedMode('ai_custom');

    Navigator.pushNamed(context, '/processing');
  }
}
