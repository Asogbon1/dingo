import 'package:flutter/material.dart';
import 'package:dingo/models/delivery_location_model.dart';

class DeliveryLocationScreen extends StatefulWidget {
  const DeliveryLocationScreen({super.key});

  @override
  State<DeliveryLocationScreen> createState() => _DeliveryLocationScreenState();
}

class _DeliveryLocationScreenState extends State<DeliveryLocationScreen> {
  bool _isForSomeoneElse = false;
  double _selectedRadiusKm = 5.0;

  final Map<String, List<String>> _nigeriaLocations = {
    'Abia': ['Aba North', 'Aba South', 'Umuahia North', 'Umuahia South'],
    'Adamawa': ['Yola North', 'Yola South', 'Mubi North', 'Mubi South'],
    'Akwa Ibom': ['Uyo', 'Eket', 'Ikot Ekpene', 'Oron'],
    'Anambra': ['Awka South', 'Onitsha North', 'Onitsha South', 'Nnewi North'],
    'Bauchi': ['Bauchi', 'Katagum', 'Misau', 'Azare'],
    'Bayelsa': ['Yenagoa', 'Brass', 'Sagbama', 'Southern Ijaw'],
    'Benue': ['Makurdi', 'Gboko', 'Benue-Adikpo', 'Otukpo'],
    'Borno': ['Maiduguri', 'Jere', 'Biu', 'Bayo'],
    'Cross River': ['Calabar Municipal', 'Calabar South', 'Ikom', 'Ogoja'],
    'Delta': ['Asaba', 'Warri South', 'Sapele', 'Ughelli North'],
    'Ebonyi': ['Abakaliki', 'Afikpo North', 'Ezza North', 'Ohaozara'],
    'Edo': ['Benin City (Oredo)', 'Egor', 'Ikpoba Okha', 'Auchi'],
    'Ekiti': ['Ado-Ekiti', 'Ikole', 'Oye', 'Ido-Osi'],
    'Enugu': ['Enugu East', 'Enugu North', 'Enugu South', 'Nsukka'],
    'FCT Abuja': ['AMAC', 'Bwari', 'Gwagwalada', 'Kuje', 'Kwali'],
    'Gombe': ['Gombe', 'Kaltungo', 'Dukku', 'Bajoga'],
    'Imo': ['Owerri Municipal', 'Owerri North', 'Orlu', 'Okigwe'],
    'Jigawa': ['Dutse', 'Hadejia', 'Kazaure', 'Gumel'],
    'Kaduna': ['Kaduna North', 'Kaduna South', 'Zaria', 'Kafanchan'],
    'Kano': ['Kano Municipal', 'Fagge', 'Dala', 'Nassarawa', 'Gwale'],
    'Katsina': ['Katsina', 'Daura', 'Funtua', 'Malumfashi'],
    'Kebbi': ['Birnin Kebbi', 'Argungu', 'Yauri', 'Zuru'],
    'Kogi': ['Lokoja', 'Okene', 'Kabba-Bunu', 'Idah'],
    'Kwara': ['Ilorin West', 'Ilorin East', 'Ilorin South', 'Offa'],
    'Lagos': ['Ikeja', 'Eti-Osa', 'Lagos Island', 'Lagos Mainland', 'Surulere', 'Kosofe', 'Ikorodu', 'Alimosho', 'Epe', 'Badagry'],
    'Nasarawa': ['Lafia', 'Karu', 'Keffi', 'Akwanga'],
    'Niger': ['Minna', 'Suleja', 'Bida', 'Kontagora'],
    'Ogun': ['Abeokuta South', 'Abeokuta North', 'Ifo', 'Ijebu Ode', 'Sagamu', 'Odeda'],
    'Ondo': ['Akure South', 'Akure North', 'Ondo West', 'Owo'],
    'Oyo': ['Ibadan North', 'Ibadan North-East', 'Ibadan North-West', 'Ibadan South-East', 'Ibadan South-West', 'Ogbomoso North', 'Oyo West', 'Iseyin'],
    'Plateau': ['Jos North', 'Jos South', 'Barkin Ladi', 'Pankshin'],
    'Rivers': ['Port Harcourt', 'Obio-Akpor', 'Bonny', 'Okrika', 'Eleme'],
    'Sokoto': ['Sokoto North', 'Sokoto South', 'Wurno', 'Tambuwal'],
    'Taraba': ['Jalingo', 'Wukari', 'Bali', 'Takum'],
    'Yobe': ['Damaturu', 'Potiskum', 'Gashua', 'Nguru'],
    'Zamfara': ['Gusau', 'Kaura Namoda', 'Talata Mafara', 'Anka'],
  };

  String? _selectedState;
  String? _selectedLGA;
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _recipientPhoneController = TextEditingController();

  @override
  void dispose() {
    _streetController.dispose();
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final availableLGAs = _selectedState != null ? _nigeriaLocations[_selectedState!] ?? [] : <String>[];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "Destination & Search Radius",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isDark ? brandPurple : brandPurple,
          ),
        ),
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
        foregroundColor: brandPurple,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Segmented Switcher Card
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1428) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white24) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isForSomeoneElse = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isForSomeoneElse ? brandPurple : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "My Delivery",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: !_isForSomeoneElse
                                ? Colors.white
                                : (isDark ? Colors.white60 : Colors.grey.shade600),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isForSomeoneElse = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isForSomeoneElse ? brandPurple : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Someone Else",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _isForSomeoneElse
                                ? Colors.white
                                : (isDark ? Colors.white60 : Colors.grey.shade600),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Recipient Section Card (Conditional)
            if (_isForSomeoneElse) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1428) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isDark ? Border.all(color: Colors.white24) : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Recipient Details",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: brandPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _recipientNameController,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                        prefixIcon: const Icon(Icons.person_outline, color: brandPurple, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _recipientPhoneController,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                      decoration: InputDecoration(
                        labelText: "Phone Number",
                        labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                        prefixIcon: const Icon(Icons.phone_outlined, color: brandPurple, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Radius Slider Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1428) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white24) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Search Coverage Radius",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: brandPurple,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: brandPurple.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "${_selectedRadiusKm.toStringAsFixed(0)} km",
                          style: const TextStyle(
                            color: brandPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _selectedRadiusKm,
                    min: 1.0,
                    max: 30.0,
                    divisions: 29,
                    activeColor: brandPurple,
                    inactiveColor: brandPurple.withValues(alpha: 0.2),
                    onChanged: (val) => setState(() => _selectedRadiusKm = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Address Inputs Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1428) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white24) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Delivery Address",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: brandPurple,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildCustomDropdownField(
                    title: _selectedState ?? "Select State",
                    icon: Icons.map_outlined,
                    brandPurple: brandPurple,
                    isSelected: _selectedState != null,
                    isDark: isDark,
                    items: _nigeriaLocations.keys.toList(),
                    onSelected: (val) {
                      setState(() {
                        _selectedState = val;
                        _selectedLGA = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildCustomDropdownField(
                    title: _selectedLGA ?? "Select LGA / Area",
                    icon: Icons.location_city_outlined,
                    brandPurple: brandPurple,
                    isSelected: _selectedLGA != null,
                    isEnabled: _selectedState != null,
                    isDark: isDark,
                    items: availableLGAs,
                    onSelected: (val) => setState(() => _selectedLGA = val),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _streetController,
                    maxLines: 2,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      labelText: "Street Address & Landmark",
                      labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                      alignLabelWithHint: true,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 28),
                        child: Icon(Icons.home_outlined, color: brandPurple, size: 20),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_selectedState == null ||
                      _selectedLGA == null ||
                      _streetController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Please fill in all address requirements"),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                    return;
                  }

                  final location = DeliveryLocation(
                    state: _selectedState!,
                    lga: _selectedLGA!,
                    streetAddress: _streetController.text,
                    isForSomeoneElse: _isForSomeoneElse,
                    recipientName:
                        _isForSomeoneElse ? _recipientNameController.text : null,
                    recipientPhone:
                        _isForSomeoneElse ? _recipientPhoneController.text : null,
                  );

                  Navigator.pop(context, location);
                },
                child: const Text(
                  "Save & Apply Location",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomDropdownField({
    required String title,
    required IconData icon,
    required Color brandPurple,
    required bool isSelected,
    bool isEnabled = true,
    required bool isDark,
    required List<String> items,
    required ValueChanged<String> onSelected,
  }) {
    return PopupMenuButton<String>(
      enabled: isEnabled,
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      constraints: const BoxConstraints(maxHeight: 220),
      color: isDark ? const Color(0xFF251C37) : Colors.white,
      itemBuilder: (BuildContext context) {
        if (items.isEmpty) {
          return [
            PopupMenuItem<String>(
              enabled: false,
              child: Text(
                "Select a state first",
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white60 : Colors.grey,
                ),
              ),
            ),
          ];
        }
        return items.map((String item) {
          return PopupMenuItem<String>(
            value: item,
            child: SizedBox(
              width: 260,
              child: Text(
                item,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
          );
        }).toList();
      },
      onSelected: onSelected,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isEnabled
              ? (isDark ? const Color(0xFF1B1428) : Colors.grey.shade50)
              : (isDark ? Colors.white10 : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isEnabled ? brandPurple : (isDark ? Colors.white38 : Colors.grey),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected
                      ? (isDark ? Colors.white : Colors.black87)
                      : (isDark ? Colors.white60 : Colors.grey.shade600),
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: isEnabled
                  ? (isDark ? Colors.white70 : Colors.black54)
                  : (isDark ? Colors.white38 : Colors.grey),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}