// ignore_for_file: deprecated_member_use, use_build_context_synchronously, use_key_in_widget_constructors, library_private_types_in_public_api, duplicate_ignore

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
//import 'package:provider/provider.dart';
import 'package:horeca_app_cms/screens/appbuildviewer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ldwsqkgakvnfiyntwwai.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxkd3Nxa2dha3ZuZml5bnR3d2FpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyNzg1MDMsImV4cCI6MjA3NTg1NDUwM30.Gn-gAtYi4lkWoc2Mcky6mRHrMTqofvnZ213tsE_8qVk',
  );

  runApp(
    //ChangeNotifierProvider(
      //create: (_) => (),
      MyApp(),
    //),
  );
}

// ==================================
// ROOT APP
// ==================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant + Preview',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.orange,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: Colors.orange,
          secondary: Colors.green,
        ),
      ),
      home: RestaurantInfoPage(userEmail: "test@email.com"),
    );
  }
}

// ==================================
// ---------------- Restaurant Info Page ----------------
class RestaurantInfoPage extends StatefulWidget {
  final String userEmail;
  const RestaurantInfoPage({required this.userEmail});

  @override
  _RestaurantInfoPageState createState() => _RestaurantInfoPageState();
}

class _RestaurantInfoPageState extends State<RestaurantInfoPage> {
  final _formKey = GlobalKey<FormState>();
  bool isSubmitted = false;

  // Files
  String? tradeLicenseFile;
  String? tlSignatoryFile;

  // Dates
  DateTime? tradeLicenseExpiry;
  DateTime? tlSignatoryExpiry;

  bool hasMultipleRestaurants = false;

  final List<String> cuisineOptions = [
    'Indian',
    'Chinese',
    'Fast Food',
    'Italian',
    'Mexican',
    'Other'
  ];

  Set<String> selectedCuisines = {};

  // Controllers
  final TextEditingController tradeLicenseNumberController =
      TextEditingController();
  final TextEditingController tlSignatoryEIDController =
      TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController ibanController = TextEditingController();
  final TextEditingController adminNameController = TextEditingController();
  final TextEditingController adminEmailController = TextEditingController();
  final TextEditingController adminContactController = TextEditingController();
  final TextEditingController restaurantNameController =
      TextEditingController();
  final TextEditingController contactNumberController =
      TextEditingController();

  List<Map<String, TextEditingController>> additionalRestaurants = [];

  // ---------------- File Picker ----------------
  Future<void> pickFile(Function(String) onFileSelected) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      onFileSelected(result.files.single.name);
    }
  }

  // ---------------- Date Picker ----------------
  Future<void> pickDate(
      BuildContext context, Function(DateTime) onDateSelected) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) onDateSelected(picked);
  }

  void addRestaurant() {
    setState(() {
      additionalRestaurants.add({
        'name': TextEditingController(),
        'telephone': TextEditingController(),
        'location': TextEditingController(),
      });
    });
  }

  // ---------------- TextField Builder ----------------
  Widget buildTextField(String label, {TextEditingController? controller}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFF51ae33), width: 1.2),
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFc1bbb4), width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  // ---------------- File + Date + Upload ----------------
  Widget fileWithDateAndUpload(
    String label,
    TextEditingController numberController,
    DateTime? selectedDate,
    Function(DateTime) onDatePicked,
    String? fileName,
    Function(String) onFilePicked,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 2,
          child: buildTextField('$label Number', controller: numberController),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: InkWell(
            onTap: () => pickDate(context, onDatePicked),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: '$label Expiry',
                floatingLabelBehavior: FloatingLabelBehavior.always,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                focusedBorder: OutlineInputBorder(
                  borderSide:
                      const BorderSide(color: Color(0xFF51ae33), width: 1.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide:
                      const BorderSide(color: Color(0xFFc1bbb4), width: 1),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                selectedDate != null
                    ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
                    : 'Select Date',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: OutlinedButton.icon(
            onPressed: () => pickFile(onFilePicked),
            icon: const Icon(Icons.upload_file, color: Color(0xFF51ae33)),
            label: Text(
              fileName ?? 'Upload',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF51ae33)),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF51ae33)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Submit ----------------
  Future<void> submitData() async {
    if (!_formKey.currentState!.validate()) return;

    if (tradeLicenseFile == null || tlSignatoryFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload all required files')),
      );
      return;
    }

    List<Map<String, String>> additional = additionalRestaurants
        .map((r) => {
              'name': r['name']!.text,
              'telephone': r['telephone']!.text,
              'location': r['location']!.text,
            })
        .toList();

    try {
      await Supabase.instance.client
          .from('restaurant_submissions')
          .insert({
            'restaurant_name': restaurantNameController.text,
            'contact_number': contactNumberController.text,
            'trade_license_number': tradeLicenseNumberController.text,
            'trade_license_expiry': tradeLicenseExpiry?.toIso8601String(),
            'trade_license_file': tradeLicenseFile,
            'tl_signatory_eid': tlSignatoryEIDController.text,
            'tl_signatory_expiry': tlSignatoryExpiry?.toIso8601String(),
            'tl_signatory_file': tlSignatoryFile,
            'bank_name': bankNameController.text,
            'iban': ibanController.text,
            'admin_name': adminNameController.text,
            'admin_email': adminEmailController.text,
            'admin_contact': adminContactController.text,
            'cuisine': jsonEncode(selectedCuisines.toList()),
            'location': locationController.text,
            'additional_restaurants': jsonEncode(additional),
            'status': 'pending',
            'user_email': widget.userEmail,
          });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AppPreviewApp()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
          title: const Text('Restaurant Information'),
          backgroundColor: Colors.orange),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: buildTextField('Restaurant Name',
                              controller: restaurantNameController)),
                      const SizedBox(width: 16),
                      Expanded(
                          flex: 1,
                          child: buildTextField('Telephone',
                              controller: contactNumberController)),
                    ],
                  ),
                  const SizedBox(height: 15),

                  fileWithDateAndUpload(
                      'Trade License',
                      tradeLicenseNumberController,
                      tradeLicenseExpiry,
                      (d) => setState(() => tradeLicenseExpiry = d),
                      tradeLicenseFile,
                      (f) => setState(() => tradeLicenseFile = f)),
                  const SizedBox(height: 15),

                  fileWithDateAndUpload(
                      'Trade License Signatory Emirates ID',
                      tlSignatoryEIDController,
                      tlSignatoryExpiry,
                      (d) => setState(() => tlSignatoryExpiry = d),
                      tlSignatoryFile,
                      (f) => setState(() => tlSignatoryFile = f)),
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                          flex: 1,
                          child: buildTextField('Bank Name',
                              controller: bankNameController)),
                      const SizedBox(width: 16),
                      Expanded(
                          flex: 1,
                          child: buildTextField('IBAN',
                              controller: ibanController)),
                    ],
                  ),
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                          flex: 1,
                          child: buildTextField('Admin Name',
                              controller: adminNameController)),
                      const SizedBox(width: 16),
                      Expanded(
                          flex: 1,
                          child: buildTextField('Admin Email',
                              controller: adminEmailController)),
                      const SizedBox(width: 16),
                      Expanded(
                          flex: 1,
                          child: buildTextField('Admin Telephone',
                              controller: adminContactController)),
                    ],
                  ),
                  const SizedBox(height: 15),

                  buildTextField('Location / Address',
                      controller: locationController),
                  const SizedBox(height: 15),

                  Text(
                    'Select Cuisine',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[800]),
                  ),
                  Column(
                    children: cuisineOptions.map((cuisine) {
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(cuisine),
                        value: selectedCuisines.contains(cuisine),
                        onChanged: (bool? val) {
                          setState(() {
                            if (val == true) {
                              selectedCuisines.add(cuisine);
                            } else {
                              selectedCuisines.remove(cuisine);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      const Text('Do you have more than one branch?'),
                      Switch(
                        value: hasMultipleRestaurants,
                        onChanged: (val) {
                          setState(() {
                            hasMultipleRestaurants = val;
                            if (!val) additionalRestaurants.clear();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  if (hasMultipleRestaurants)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...additionalRestaurants.map(
                          (r) => Row(
                            children: [
                              Expanded(
                                  flex: 1,
                                  child: buildTextField('Area Name',
                                      controller: r['name'])),
                              const SizedBox(width: 16),
                              Expanded(
                                  flex: 1,
                                  child: buildTextField('Location',
                                      controller: r['location'])),
                              const SizedBox(width: 16),
                              Expanded(
                                  flex: 1,
                                  child: buildTextField('Telephone',
                                      controller: r['telephone'])),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: addRestaurant,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Another Restaurant'),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),

                  Center(
                    child: ElevatedButton(
                      onPressed: submitData,
                      child:
                          const Text('Submit', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Admin Approval Page ----------------
class AdminApprovalPage extends StatefulWidget {
  @override
  _AdminApprovalPageState createState() => _AdminApprovalPageState();
}

class _AdminApprovalPageState extends State<AdminApprovalPage> {
  List<dynamic> submissions = [];

  Future<void> fetchPending() async {
    try {
      final response = await Supabase.instance.client
          .from('restaurant_submissions')
          .select()
          .eq('status', 'pending');

      setState(() {
        submissions = response as List<dynamic>;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching submissions: $e')),
      );
    }
  }

  Future<void> approve(String id) async {
    try {
      await Supabase.instance.client
          .from('restaurant_submissions')
          .update({'status': 'approved'})
          .eq('id', id);

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Approved')));
      fetchPending();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to approve: $e')));
    }
  }
  @override
  void initState() {
    super.initState();
    fetchPending();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Admin Approval'), backgroundColor: Colors.orange),
      body: submissions.isEmpty
          ? const Center(child: Text('No pending submissions'))
          : ListView.builder(
              itemCount: submissions.length,
              itemBuilder: (context, index) {
                final s = submissions[index];
                return Card(
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    title: Text(s['restaurant_name'] ?? 'Unnamed'),
                    subtitle: Text('Submitted by: ${s['user_email']}'),
                    trailing: ElevatedButton(
                      onPressed: () => approve(s['id'].toString()),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF51ae33)),
                      child: const Text('Approve'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
