import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Controllers
  final TextEditingController nameController =
      TextEditingController(text: "User name");
  final TextEditingController mobileController =
      TextEditingController(text: "+971 555 123 456");
  final TextEditingController emailController =
      TextEditingController(text: "user.name@email.com");

  DateTime? selectedDate;
  bool isLoading = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() => selectedDate = pickedDate);
    }
  }

  Future<void> _saveProfile() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile updated successfully!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Responsiveness setup
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    double fontScale(double base) => base * (width / 390); // base on iPhone 12 width
    double spacing(double base) => base * (height / 844); // base on iPhone 12 height

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: fontScale(18),
          ),
        ),
        backgroundColor: const Color(0xFFee7402),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF51ae33)))
            : SingleChildScrollView(
                padding: EdgeInsets.all(spacing(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Picture
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: spacing(50),
                            backgroundImage: const AssetImage(
                                'assets/icons/profile_placeholder.png'),
                            backgroundColor: Colors.grey,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF51ae33),
                              ),
                              padding: EdgeInsets.all(spacing(6)),
                              child: Icon(Icons.edit,
                                  color: Colors.white, size: fontScale(20)),
                            ),
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: spacing(30)),

                    _buildLabel("Full Name", fontScale(16)),
                    SizedBox(height: spacing(6)),
                    _buildTextField(
                      controller: nameController,
                      icon: Icons.person,
                      fontScale: fontScale,
                      spacing: spacing,
                    ),
                    SizedBox(height: spacing(20)),

                    _buildLabel("Mobile Number", fontScale(16)),
                    SizedBox(height: spacing(6)),
                    _buildTextField(
                      controller: mobileController,
                      icon: Icons.phone,
                      keyboard: TextInputType.phone,
                      fontScale: fontScale,
                      spacing: spacing,
                    ),
                    SizedBox(height: spacing(20)),

                    _buildLabel("Email", fontScale(16)),
                    SizedBox(height: spacing(6)),
                    _buildTextField(
                      controller: emailController,
                      icon: Icons.email,
                      readOnly: true,
                      keyboard: TextInputType.emailAddress,
                      fontScale: fontScale,
                      spacing: spacing,
                    ),
                    SizedBox(height: spacing(20)),

                    _buildLabel("Date of Birth", fontScale(16)),
                    SizedBox(height: spacing(6)),
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: spacing(15),
                          horizontal: spacing(15),
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(spacing(10)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today,
                                color: const Color(0xFF51ae33),
                                size: fontScale(20)),
                            SizedBox(width: spacing(10)),
                            Text(
                              selectedDate == null
                                  ? "Select your date of birth"
                                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                              style: TextStyle(fontSize: fontScale(16)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: spacing(40)),

                    // Save Button
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF51ae33),
                          padding: EdgeInsets.symmetric(
                            horizontal: spacing(60),
                            vertical: spacing(14),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(spacing(10)),
                          ),
                        ),
                        onPressed: _saveProfile,
                        child: Text(
                          "Save Changes",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: fontScale(18),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildLabel(String text, double fontSize) {
    return Text(
      text,
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSize),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    TextInputType? keyboard,
    required double Function(double) fontScale,
    required double Function(double) spacing,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboard,
      decoration: InputDecoration(
        prefixIcon: Icon(icon,
            color: const Color(0xFF51ae33), size: fontScale(20)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(spacing(10)),
        ),
      ),
      style: TextStyle(fontSize: fontScale(15)),
    );
  }
}
