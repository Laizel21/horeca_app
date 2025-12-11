  // ignore_for_file: deprecated_member_use, avoid_print, use_key_in_widget_constructors, library_private_types_in_public_api , avoid_web_libraries_in_flutter, use_build_context_synchronously, unnecessary_to_list_in_lists

  //import 'dart:ffi';
  import 'dart:io';
  import 'dart:typed_data';
  import 'dart:html' as html; // used only for download on web
  import 'package:excel/excel.dart' hide Border; // add `excel: ^2.0.0` to pubspec.yaml
  import 'package:flutter/services.dart' show rootBundle;
  import 'package:flutter/material.dart' hide Size;
  import 'package:file_picker/file_picker.dart';
  import 'package:horeca_app_cms/screens/rightpagepanel.dart';
  import 'package:supabase_flutter/supabase_flutter.dart';


  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    await Supabase.initialize(
      url: 'https://ldwsqkgakvnfiyntwwai.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxkd3Nxa2dha3ZuZml5bnR3d2FpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyNzg1MDMsImV4cCI6MjA3NTg1NDUwM30.Gn-gAtYi4lkWoc2Mcky6mRHrMTqofvnZ213tsE_8qVk',
    );
    runApp(const AppPreviewApp());
  }

  class AppPreviewApp extends StatelessWidget {
    const AppPreviewApp();

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'App Preview Builder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: Colors.orange,
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: Colors.orange,
            secondary: Colors.green,
          ),
        ),
        home: const AppPreviewPage(),
      );
    }
  }

  class AppPreviewPage extends StatefulWidget {
    const AppPreviewPage();

    @override
    _AppPreviewPageState createState() => _AppPreviewPageState();
  }

  class _AppPreviewPageState extends State<AppPreviewPage> {
    // ---------------- LEFT PANEL LOGIC ----------------
    File? logoFile;
    Uint8List? logoBytes; // <-- support web/logo bytes

    // Menu image support (now supports File and bytes)
    File? newMenuImage;
    Uint8List? newMenuImageBytes;

    List<MenuItem> menuItems = [];
    List<String> modifiers = [];

    final TextEditingController menuNameController = TextEditingController();
    final TextEditingController menuDescController = TextEditingController();
    final TextEditingController menuPriceController = TextEditingController();
    final TextEditingController modifierController = TextEditingController();
    final TextEditingController modifierPriceController = TextEditingController();

    final supabase = Supabase.instance.client;

    // ---------------- RIGHT PANEL LOGIC ----------------
    // PromoItem supports both File (desktop/mobile) and raw bytes (web).
    List<PromoItem> promos = [];
    List<PromoItem> loyaltyOffers = [];
    int promoIndex = 0;
    int loyaltyIndex = 0;

    bool restaurantPlacement = false;
    bool promoPlacement = false;
    bool loyaltyPlacement = false;
    bool get isNextEnabled => menuItems.isNotEmpty;

    final TextEditingController promoDescController = TextEditingController();
    final TextEditingController loyaltyDescController = TextEditingController();

    // ---------------- IMAGE PICKER (works on desktop/mobile/web)
    //
    // Returns:
    // - File on platforms with a path (desktop/mobile)
    // - Uint8List bytes when picked via web (or when bytes exist)
    //
    Future<dynamic> pickImage() async {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
      if (result == null) return null;

      final picked = result.files.single;
      // Prefer bytes if available (web)
      if (picked.bytes != null) {
        return picked.bytes!;
      }
      // Otherwise use path (desktop/mobile)
      if (picked.path != null) {
        return File(picked.path!);
      }
      return null;
    }

    /// Upload + parse Excel (works on web and mobile/desktop)
    /// Option A: images ignored — we only parse name, description, price, modifiers
    Future<void> uploadMenuExcel() async {
      // Accept both xlsx and xls, request bytes for web
      FilePickerResult? result;
      try {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['xlsx', 'xls'],
          withData: true, // ensures bytes are provided on web
        );
      } catch (e) {
        print('File picker error: $e');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to open file picker: $e')));
        return;
      }

      if (result == null) {
        // user cancelled
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No file selected')));
        return;
      }

      final picked = result.files.single;
      Uint8List bytes;

      if (picked.bytes != null) {
        bytes = picked.bytes!;
      } else if (picked.path != null) {
        try {
          bytes = await File(picked.path!).readAsBytes();
        } catch (e) {
          print('Failed to read file from path: $e');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to read selected file')));
          return;
        }
      } else {
        print('No bytes and no path available for selected file');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selected file not available')));
        return;
      }

      // Parse excel
      try {
        final excel = Excel.decodeBytes(bytes);
        if (excel.tables.isEmpty) {
          print('Excel has no sheets');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel has no sheets')));
          return;
        }

        final sheet = excel.tables.entries.first.value; // first sheet
        if (sheet.maxRows == 0 || sheet.rows.isEmpty) {
          print('Sheet is empty');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel sheet is empty')));
          return;
        }

        // read header row (0)
        final headerRow = sheet.rows[0];
        final Map<String, int> headerMap = {};
        for (int c = 0; c < headerRow.length; c++) {
          final cell = headerRow[c];
          if (cell == null || cell.value == null) continue;
          final h = cell.value.toString().trim().toLowerCase();
          headerMap[h] = c;
        }

        // find best matching header keys (fallback to defaults)
        final nameKey = headerMap.keys.firstWhere((k) => k.contains('name'), orElse: () => 'name');
        final descKey = headerMap.keys.firstWhere((k) => k.contains('desc') || k.contains('description'), orElse: () => 'description');
        final priceKey = headerMap.keys.firstWhere((k) => k.contains('price'), orElse: () => 'price');
        final modsKey = headerMap.keys.firstWhere((k) => k.contains('modifier') || k.contains('modifiers'), orElse: () => 'modifiers');

        final int? nameCol = headerMap[nameKey];
        final int? descCol = headerMap[descKey];
        final int? priceCol = headerMap[priceKey];
        final int? modsCol = headerMap[modsKey];

        final List<MenuItem> parsedItems = [];

        // start from row index 1 (row 0 is header)
        for (int r = 1; r < sheet.rows.length; r++) {
          final row = sheet.rows[r];
          // skip fully empty rows
          if (row.every((cell) => cell == null || cell.value == null || cell.value.toString().trim().isEmpty)) {
            continue;
          }

          String name = '';
          String description = '';
          double price = 0;
          List<String> parsedMods = [];

          // name (fallback to first column if no header)
          if (nameCol != null && nameCol < row.length && row[nameCol]?.value != null) {
            name = row[nameCol]!.value.toString().trim();
          } else if (row.isNotEmpty && row[0]?.value != null) {
            name = row[0]!.value.toString().trim();
          }

          if (descCol != null && descCol < row.length && row[descCol]?.value != null) {
            description = row[descCol]!.value.toString().trim();
          }

          if (priceCol != null && priceCol < row.length && row[priceCol]?.value != null) {
            final raw = row[priceCol]!.value.toString().trim();
            price = double.tryParse(raw.replaceAll(',', '')) ?? 0;
          } else {
            // fallback: find first numeric cell
            for (final cell in row) {
              if (cell?.value == null) continue;
              final s = cell!.value.toString().trim();
              final tryNum = double.tryParse(s.replaceAll(',', ''));
              if (tryNum != null) {
                price = tryNum;
                break;
              }
            }
          }

          if (modsCol != null && modsCol < row.length && row[modsCol]?.value != null) {
            final raw = row[modsCol]!.value.toString().trim();
            if (raw.isNotEmpty) {
              parsedMods = raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
            }
          }

          // Only add if name exists
          if (name.isNotEmpty) {
            parsedItems.add(MenuItem(name: name, description: description, modifiers: parsedMods, price: price));
          }
        }
        if (parsedItems.isEmpty) 
        {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No menu items parsed from Excel')));
          print('No items parsed from Excel (check headers/rows).');
        } else {
          setState(() {
            // Option A: replace menu with uploaded items (images ignored)
            menuItems = parsedItems;
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Imported ${parsedItems.length} menu items')));
          print('Parsed ${parsedItems.length} menu items from Excel.');
        }
      } catch (e, st) {
        print('Excel parse error: $e\n$st');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to parse Excel: $e')));
      }
    }
    
    Future<void> uploadRestaurantLogo({
    required String restaurantId,
    File? file,
    Uint8List? bytes,
  }) async {
    try {
      final bucketName = 'restaurant-assets';
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
      final path = 'restaurant_logos/$fileName';

      // ---- Upload to Supabase Storage ----
      if (file != null) {
        final fileBytes = await file.readAsBytes();
        await Supabase.instance.client.storage.from(bucketName).uploadBinary(path, fileBytes);
      } else if (bytes != null) {
        await Supabase.instance.client.storage.from(bucketName).uploadBinary(path, bytes);
      } else {
        throw Exception('No file or bytes provided for upload');
      }

      // ---- Insert logo record with forced type ‘logo’ ----
      await supabase.from('restaurant_images').insert({
        'image_path': path,
        'type': 'logo',        // <--- THIS IS THE ONLY TYPE YOU WANT
        'uploaded_at': DateTime.now().toIso8601String(),
      });

      print('Restaurant logo saved as type=logo!');
    } catch (e) {
      print('Upload failed: $e');
    }
  }


    // --- kept for compatibility but not used for Excel import images ---
    Future<void> pickMenuExcelFile() async {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null && result.files.single.bytes != null) {
        final bytes = result.files.single.bytes!;
        print("Uploaded menu Excel (web): ${bytes.length} bytes");
      } else {
        print("No file selected or file has no bytes.");
      }
    }

    // ✅ Download sample template from assets
    void downloadTemplate() async {
      try {
        final data = await rootBundle.load('assets/menu_template.xlsx');
        final bytes = data.buffer.asUint8List();
        final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        final url = html.Url.createObjectUrlFromBlob(blob);

        final anchor = html.AnchorElement(href: url)
          ..download = "menu_template.xlsx"
          ..style.display = "none";

        html.document.body!.append(anchor);
        anchor.click();
        anchor.remove();
        html.Url.revokeObjectUrl(url);

        print("Download started");
      } catch (e) {
        print("DOWNLOAD ERROR: $e");
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
      }
    }

    // ---------- rest of your helpers (unchanged) ----------
    void addModifier() {
      final modifierName = modifierController.text.trim();
      final modifierPriceText = modifierPriceController.text.trim();

      //check if fields are empty
      if (modifierName.isEmpty || modifierPriceText.isEmpty) {
        return;
      }

      //check if price is numeric
      final modifierPrice = double.tryParse(modifierPriceText);
      if (modifierPrice == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text ('Modifier price should only be a number'),
            backgroundColor: Colors.red,
          ),
        );
        return; // do not add this modifier

      }
      //Add modifier in formatted price
      String formatted = "$modifierName - AED ${modifierPrice.toStringAsFixed(2)}";

      setState(() {
        modifiers.add(formatted);
        modifierController.clear();
        modifierPriceController.clear();
      });


      if (modifierController.text.trim().isEmpty || modifierPriceController.text.trim().isEmpty) {
        return;
      }

      //String formatted = "${modifierController.text.trim()} - AED ${modifierPriceController.text.trim()}";

      setState(() {
        modifiers.add(formatted);
        modifierController.clear();
        modifierPriceController.clear();
      });
    }

    void addMenuItem() {
      final name = menuNameController.text.trim();
      final priceText = menuPriceController.text.trim();

      //check if price is numeric
      final price = double.tryParse(priceText);
      if (name.isEmpty || priceText.isEmpty ) {
        return;
      }

      if (price == null){
        //show error if price is not numeric
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Price should only be a number'),
            backgroundColor: Colors.red,
            ),
          );
          return;
      }

      setState(() {
        menuItems.insert(
          0,
          MenuItem(
            name: name, 
            description: menuDescController.text.trim(), 
            modifiers: List<String>.from(modifiers), 
            price: price,
            imageFile: newMenuImage,
            imageBytes: newMenuImageBytes,
            ),
          );
        
         //clear input fields 
          menuNameController.clear();
          menuDescController.clear();
          menuPriceController.clear();
          newMenuImage = null;
          newMenuImageBytes = null;
          modifiers.clear();
      });

      if (menuNameController.text.trim().isEmpty || menuPriceController.text.trim().isEmpty) {
        return;
      }

      setState(() {
        // Insert new MenuItem at the top of the list
        menuItems.insert(
          0,
          MenuItem(
            name: menuNameController.text.trim(),
            description: menuDescController.text.trim(),
            modifiers: List<String>.from(modifiers),
            price: double.tryParse(menuPriceController.text.trim()) ?? 0,
            imageFile: newMenuImage,
            imageBytes: newMenuImageBytes,
          ),
        );

        // clear input fields and the temporary image vars
        menuNameController.clear();
        menuDescController.clear();
        menuPriceController.clear();
        newMenuImage = null;
        newMenuImageBytes = null;
        modifiers.clear();
      });
    }

    // Add promo image (accepts either File or Uint8List)
    void addPromoImage(dynamic picked) {
      if (picked == null) return;
      setState(() {
        final item = PromoItem();
        if (picked is File) {
          item.imageFile = picked;
        } else if (picked is Uint8List) {
          item.imageBytes = picked;
        }
        item.description = promoDescController.text;
        promos.add(item);
        // set index to last added and sync the controller
        promoIndex = promos.length - 1;
        _syncPromoController();
      });
      promoDescController.clear();
    }

    // Add loyalty image (accepts either File or Uint8List)
    void addLoyaltyImage(dynamic picked) {
      if (picked == null) return;
      setState(() {
        final item = PromoItem();
        if (picked is File) {
          item.imageFile = picked;
        } else if (picked is Uint8List) {
          item.imageBytes = picked;
        }
        item.description = loyaltyDescController.text;
        loyaltyOffers.add(item);
        loyaltyIndex = loyaltyOffers.length - 1;
        _syncLoyaltyController();
      });
      loyaltyDescController.clear();
    }

    // Remove currently selected promo
    void removeCurrentPromo() {
      if (promos.isEmpty) return;
      setState(() {
        promos.removeAt(promoIndex);
        if (promoIndex >= promos.length) promoIndex = promos.length - 1;
        if (promoIndex < 0) promoIndex = 0;
        _syncPromoController();
      });
    }

    // Remove currently selected loyalty offer
    void removeCurrentLoyalty() {
      if (loyaltyOffers.isEmpty) return;
      setState(() {
        loyaltyOffers.removeAt(loyaltyIndex);
        if (loyaltyIndex >= loyaltyOffers.length) loyaltyIndex = loyaltyOffers.length - 1;
        if (loyaltyIndex < 0) loyaltyIndex = 0;
        _syncLoyaltyController();
      });
    }

    void nextPromo() {
      if (promos.isEmpty) return;
      setState(() {
        promoIndex = (promoIndex + 1) % promos.length;
        _syncPromoController();
      });
    }

    void prevPromo() {
      if (promos.isEmpty) return;
      setState(() {
        promoIndex = (promoIndex - 1 + promos.length) % promos.length;
        _syncPromoController();
      });
    }

    void nextLoyalty() {
      if (loyaltyOffers.isEmpty) return;
      setState(() {
        loyaltyIndex = (loyaltyIndex + 1) % loyaltyOffers.length;
        _syncLoyaltyController();
      });
    }

    void prevLoyalty() {
      if (loyaltyOffers.isEmpty) return;
      setState(() {
        loyaltyIndex = (loyaltyIndex - 1 + loyaltyOffers.length) % loyaltyOffers.length;
        _syncLoyaltyController();
      });
    }

    // Keep controllers and lists in sync
    void _syncPromoController() {
      if (promos.isEmpty) {
        promoDescController.text = '';
      } else {
        final text = promos[promoIndex].description;
        promoDescController.value = promoDescController.value.copyWith(text: text, selection: TextSelection.collapsed(offset: text.length));
      }
    }

    void _syncLoyaltyController() {
      if (loyaltyOffers.isEmpty) {
        loyaltyDescController.text = '';
      } else {
        final text = loyaltyOffers[loyaltyIndex].description;
        loyaltyDescController.value = loyaltyDescController.value.copyWith(text: text, selection: TextSelection.collapsed(offset: text.length));
      }
    }

    @override
    void initState() {
      super.initState();

      // When the user types into the promo description field, update current promo item's description
      promoDescController.addListener(() {
        if (promos.isEmpty) return;
        final currentText = promoDescController.text;
        promos[promoIndex].description = currentText;
        // no heavy setState to keep typing smooth; UI preview shows image immediately; description saved to item
      });

      // Same for loyalty
      loyaltyDescController.addListener(() {
        if (loyaltyOffers.isEmpty) return;
        final currentText = loyaltyDescController.text;
        loyaltyOffers[loyaltyIndex].description = currentText;
      });
    }

    @override
    void dispose() {
      menuNameController.dispose();
      menuDescController.dispose();
      menuPriceController.dispose();
      modifierController.dispose();
      modifierPriceController.dispose();
      promoDescController.dispose();
      loyaltyDescController.dispose();
      super.dispose();
    }

    InputDecoration getInputDecoration(String label) {
      return InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        floatingLabelStyle: const TextStyle(color: Colors.orange),
        border: const OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.green, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      );
    }

    Widget imagePickerBox({
      required VoidCallback onTap,
      File? image,
      Uint8List? imageBytes,
      double size = 120,
      String placeholder = 'Click here',
      bool greyBoxOnly = false,
    }) {
      Widget child;
      if (imageBytes != null) {
        child = Image.memory(imageBytes, fit: BoxFit.cover);
      } else if (image != null) {
        child = Image.file(image, fit: BoxFit.cover);
      } else {
        child = Center(
          child: Text(
            placeholder,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        );
      }

      return InkWell(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: greyBoxOnly ? Colors.grey[300] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: child,
          ),
        ),
      );
    }

    // ---------------- UI ----------------
    @override
    Widget build(BuildContext context) {
      const double phoneWidth = 320;
      const double phoneHeight = 640;

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('App Preview Builder'),
          backgroundColor: Colors.orange,
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // LEFT PANEL
            Container(
              width: 500,
              color: Colors.grey[100],
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Basic Subscription', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),

                  // LOGO picker + remove button (keeps layout same but makes logo work on web & desktop)
                  Row(
                    children: [
                      imagePickerBox(
                        image: logoFile,
                        imageBytes: logoBytes,
                        size: 120,
                        placeholder: 'Add \nRestaurant Logo',
                        onTap: () async {
                          final picked = await pickImage();
                          if (picked == null) return;

                          setState(() {
                            if (picked is File) {
                              logoFile = picked;
                              logoBytes = null;
                            } else if (picked is Uint8List) {
                              logoBytes = picked;
                              logoFile = null;
                            }
                          });

                          // ✅ Upload to Supabase immediately after picking
                          try {
                            await uploadRestaurantLogo(
                              restaurantId: "YOUR_RESTAURANT_ID", // <-- replace with actual restaurant ID
                              file: picked is File ? picked : null,
                              bytes: picked is Uint8List ? picked : null,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Logo uploaded successfully!')),
                            );
                          } catch (e) {
                            print('Logo upload error: $e');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Logo upload failed!')),
                            );
                          }
                        },

                      ),
                      const SizedBox(width: 8),
                      // Remove logo button (single remove button as requested)
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            onPressed: (logoFile == null && logoBytes == null) ? null : () => setState(() {
                              logoFile = null;
                              logoBytes = null;
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ---------------------------
                  // ADDED MENU ITEMS (NEWEST FIRST) - SHOW ABOVE the Add-section
                  // ---------------------------
                  if (menuItems.isNotEmpty)
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Added Menu Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      Column(
                        children: [
                          // menuItems is maintained with newest-first via insert(0,...)
                          ...menuItems.asMap().entries.map((e) {
                            final item = e.value;
                            return Card(
                              child: ListTile(
                                leading: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: item.imageBytes != null
                                        ? Image.memory(item.imageBytes!, fit: BoxFit.cover)
                                        : (item.imageFile != null ? Image.file(item.imageFile!, fit: BoxFit.cover) : const Icon(Icons.fastfood, color: Colors.grey)),
                                  ),
                                ),
                                title: Text(item.name),
                                subtitle: Text('AED ${item.price.toStringAsFixed(2)}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => setState(() => menuItems.removeAt(e.key)),
                                ),
                              ),
                            );
                          // ignore: unnecessary_to_list_in_spreads
                          }).toList(),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ]),

                  // ---------------------------
                  // Upload + Download + Add Menu Item SECTION (STAYS AT BOTTOM)
                  // ---------------------------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                      const Text(
                        'Add Menu Item', 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                    ),
                    //Info icon
                    Positioned(
                      right: -19,
                      top: -15,
                      child:MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Tooltip(
                          message: "Add menu items manually or upload via Excel",
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle
                            ),
                            child: const Icon(
                              Icons.info_outline,
                              size: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                        ],
                    ),

                      Row(
                        children: [
                          // Upload Menu Button with Info on the left
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Info icon
                              ElevatedButton(
                                onPressed: uploadMenuExcel,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  ),
                                  child: const Text(
                                    'Upload Menu', style: TextStyle(color: Colors.white, fontSize: 14)
                                  ),
                                  ),

                                  // Info icon positioned
                              Positioned(
                                right: -6,
                                top: -6,
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Tooltip(
                                    message: "Upload menu from Microsoft Excel",
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.info_outline,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 6),
                              
                            ],
                          ),

                          const SizedBox(width: 8),

                          // Download button with existing info (no changes)
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.download, color: Colors.green, size: 26),
                                onPressed: downloadTemplate,
                              ),
                              Positioned(
                                right: -6,
                                top: -6,
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Tooltip(
                                    message: "Download Excel template to fill and upload menu",
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                                      child: const Icon(Icons.info_outline, size: 14, color: Colors.grey),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Add Menu Item Section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Column for Item Name + Price
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 200,
                            child: TextField(
                              controller: menuNameController,
                              decoration: getInputDecoration('Item Name'),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 200,
                            child: TextField(
                              controller: menuPriceController,
                              decoration: getInputDecoration('Price (AED)'),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 300,
                            child: TextField(
                              controller: menuDescController,
                              decoration: getInputDecoration('Description (30 Characters Max.)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),

                      // Image picker
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          imagePickerBox(
                            image: newMenuImage,
                            imageBytes: newMenuImageBytes,
                            size: 100,
                            placeholder: 'Add\nItem Image',
                            onTap: () async {
                              final picked = await pickImage();
                              if (picked == null) return;
                              if (picked is File) {
                                setState(() {
                                  newMenuImage = picked;
                                  newMenuImageBytes = null;
                                });
                              } else if (picked is Uint8List) {
                                setState(() {
                                  newMenuImageBytes = picked;
                                  newMenuImage = null;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 6),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            onPressed: (newMenuImage == null && newMenuImageBytes == null)
                                ? null
                                : () => setState(() {
                                      newMenuImage = null;
                                      newMenuImageBytes = null;
                                    }),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Modifiers row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: modifierController,
                          decoration: getInputDecoration('Modifier'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: modifierPriceController,
                          decoration: getInputDecoration('Price (AED)'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: addModifier,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        child: const Text('Add', style: TextStyle(color: Colors.white)),
                      )
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Display modifier chips
                  Wrap(
                    spacing: 6,
                    children: modifiers
                        .map((m) => Chip(
                              label: Text(m),
                              onDeleted: () => setState(() => modifiers.remove(m)),
                            ))
                        .toList(),
                  ),

                  const SizedBox(height: 10),

                          ElevatedButton(
            onPressed: addMenuItem,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Upload Menu Item', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Text(
                  "Confirm complete menu uploaded and proceed to",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              GestureDetector(
                onTap: isNextEnabled
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => RightPanelPage()),
                        );
                      }
                    : null,
                child: Container(
                  height: 42,
                  width: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isNextEnabled ? Colors.orange : Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "Next Page",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
                ]),
              ),
            ),  

            // PHONE PREVIEW
            Expanded(
              child: Center(
                child: Container(
                  width: phoneWidth,
                  height: phoneHeight,
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(40), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.5), blurRadius: 12)], border: Border.all(color: Colors.black, width: 4)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(38),
                    child: Container(
                      color: Colors.white,
                      child: Column(children: [
                        Container(height: 28, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(height: 40, width: double.infinity, color: Colors.orange, alignment: Alignment.center, child: const Text("Restaurant Name", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),

                        const SizedBox(height: 8),

                        // header icons row
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                            children: [
                            const Text('Your Restaurant', 
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                            //-- Your Promos + info icon
                            Row(
                              children: [
                                const Text('Your Promos', 
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                                const SizedBox(width: 4),
                                Tooltip(
                                  message: "Click \"Next page\" to upload promos",
                                  child: const Icon(Icons.info_outline,
                                      size:12, color: Colors.red),
                                ),
                              ],
                            ),

                            //-- Your Loyalty + info icon
                            Row(
                              children: [
                                const Text('Your Loyalty', 
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                                const SizedBox(width: 4),
                                Tooltip(
                                  message: "Click \"Next page\" to upload loyalty offers",
                                  child: const Icon(Icons.info_outline,
                                      size:12, color: Colors.red),
                                ),
                              ],
                            ), 
                          ],
                        ),
                        ),
                        const SizedBox(height: 4),

                        // promo/loyalty up arrows
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(children: [
                            const SizedBox(width: 90),
                            Expanded(child: Center(child: InkWell(onTap: prevPromo, child: const Icon(Icons.keyboard_arrow_up, size: 22)))),
                            Expanded(child: Center(child: InkWell(onTap: prevLoyalty, child: const Icon(Icons.keyboard_arrow_up, size: 22))))
                          ]),
                        ),
                        const SizedBox(height: 8),

                        // logo + promos + loyalty
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(children: [
                            Column(children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: (logoBytes != null)
                                      ? Image.memory(logoBytes!, fit: BoxFit.cover)
                                      : (logoFile != null ? Image.file(logoFile!, fit: BoxFit.cover) : const Center(child: Icon(Icons.restaurant_menu, size: 32, color: Colors.grey))),
                                ),
                              )
                            ]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(children: [
                                Container(
                                  width: double.infinity,
                                  height: 90,
                                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[300]!)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: promos.isEmpty
                                        ? const Center(child: Icon(Icons.local_offer, size: 28, color: Colors.grey))
                                        : (promos[promoIndex].imageBytes != null
                                            ? Image.memory(promos[promoIndex].imageBytes!, fit: BoxFit.cover)
                                            : (promos[promoIndex].imageFile != null ? Image.file(promos[promoIndex].imageFile!, fit: BoxFit.cover) : const SizedBox())),
                                  ),
                                )
                              ]),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(children: [
                                Container(
                                  width: double.infinity,
                                  height: 90,
                                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[300]!)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: loyaltyOffers.isEmpty
                                        ? const Center(child: Icon(Icons.card_giftcard, size: 28, color: Colors.grey))
                                        : (loyaltyOffers[loyaltyIndex].imageBytes != null
                                            ? Image.memory(loyaltyOffers[loyaltyIndex].imageBytes!, fit: BoxFit.cover)
                                            : (loyaltyOffers[loyaltyIndex].imageFile != null ? Image.file(loyaltyOffers[loyaltyIndex].imageFile!, fit: BoxFit.cover) : const SizedBox())),
                                  ),
                                )
                              ]),
                            ),
                          ]),
                        ),

                        const SizedBox(height: 6),

                        // promo/loyalty down arrows
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(children: [
                            const SizedBox(width: 90),
                            Expanded(child: Center(child: InkWell(onTap: nextPromo, child: const Icon(Icons.keyboard_arrow_down, size: 22)))),
                            Expanded(child: Center(child: InkWell(onTap: nextLoyalty, child: const Icon(Icons.keyboard_arrow_down, size: 22))))
                          ]),
                        ),

                        const SizedBox(height: 10),

                        // Menu header
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Align(alignment: Alignment.centerLeft, child: Text('Menu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
                        const SizedBox(height: 6),

                        // Menu list
                        Expanded(
                          child: ListView.builder(
                            physics: const ClampingScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: menuItems.length,
                            itemBuilder: (context, index) {
                              final item = menuItems[index];

                              // show item image if available (supports bytes and File), otherwise placeholder
                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: item.imageBytes != null
                                            ? Image.memory(item.imageBytes!, fit: BoxFit.cover)
                                            : (item.imageFile != null ? Image.file(item.imageFile!, fit: BoxFit.cover) : const Icon(Icons.fastfood, color: Colors.grey)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        Text('AED ${item.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                                        if (item.description.isNotEmpty) Text(item.description, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                        if (item.modifiers.isNotEmpty) Text('Modifiers: ${item.modifiers.join(', ')}', style: const TextStyle(fontSize: 10, color: Colors.black45)),
                                      ]),
                                    ),

                                    Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
                                      Icon(Icons.remove_circle_outline, color: Colors.orange),
                                      SizedBox(height: 6),
                                      Text('0', style: TextStyle(fontWeight: FontWeight.bold)),
                                      SizedBox(height: 6),
                                      Icon(Icons.add_circle_outline, color: Colors.orange),
                                    ])
                                  ]),
                                ),
                              );
                            },
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  // ---------------- DATA CLASSES ----------------

  class MenuItem {
    final String name;
    final String description;
    final List<String> modifiers;
    final double price;
    final File? imageFile;
    final Uint8List? imageBytes;

    MenuItem({
      required this.name,
      required this.description,
      required this.modifiers,
      required this.price,
      this.imageFile,
      this.imageBytes,
    });
  }

  // PromoItem holds either a File (desktop/mobile) or image bytes (web)
  class PromoItem {
    File? imageFile;
    Uint8List? imageBytes;
    String description = "";

    PromoItem({this.imageFile, this.imageBytes, this.description = ""});
  }

  class ThankYouPage extends StatelessWidget {
    final double amountToPay;

    const ThankYouPage({super.key, required this.amountToPay});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Thank you for your submission!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                "You have to pay an amount of AED $amountToPay",
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }
  }
