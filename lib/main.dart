import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Tema + Ana Sayfa
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorSchemeSeed: const Color(0xFF7F7FD5),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8F9FB),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kullanıcı Formu',
      theme: theme,
      home: const FormPage(),
    );
  }
}

/// Form Sayfası (Stateful: çünkü kullanıcı seçimleri değişiyor)
class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  // --- Form alanları ---
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();

  String? _gender; // 'Kadın', 'Erkek', 'Diğer'
  bool _isAdult = false; // Reşit misiniz?
  bool _smoke = false; // Sigara kullanıyor musunuz?
  double _cigPerDay = 10; // Slider başlangıç

  // Gönderimden sonra özeti göstermek için:
  bool _showSummary = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus(); // klavyeyi kapat
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      setState(() => _showSummary = false);
      return;
    }
    if (_smoke) {
      // İstersen slider için ek kural koyabilirsin (örn: 0 olmasın)
      // Burada gerek görmedim; 0 da seçilebilir olsun.
    }
    setState(() {
      _showSummary = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kullanıcı Bilgi Formu"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _headerCard(),

                const SizedBox(height: 16),

                // FORM
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Ad Soyad
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: "Adınız ve Soyadınız",
                          hintText: "Örn. Cemre Araz",
                          prefixIcon: Icon(Icons.person),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return "Lütfen ad-soyad giriniz.";
                          }
                          if (v.trim().split(' ').length < 2) {
                            return "Lütfen ad ve soyad giriniz.";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Cinsiyet (Dropdown)
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: "Cinsiyetinizi seçiniz",
                          prefixIcon: Icon(Icons.wc),
                        ),
                        value: _gender,
                        items: const [
                          DropdownMenuItem(
                            value: "Kadın",
                            child: Text("Kadın"),
                          ),
                          DropdownMenuItem(
                            value: "Erkek",
                            child: Text("Erkek"),
                          ),
                          DropdownMenuItem(
                            value: "Diğer",
                            child: Text("Diğer"),
                          ),
                        ],
                        onChanged: (val) => setState(() => _gender = val),
                        validator: (v) =>
                            v == null ? "Lütfen bir seçim yapınız." : null,
                      ),

                      const SizedBox(height: 4),

                      // Reşit misiniz? (CheckboxListTile)
                      CheckboxListTile(
                        title: const Text("Reşit misiniz?"),
                        value: _isAdult,
                        onChanged: (val) =>
                            setState(() => _isAdult = val ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),

                      // Sigara kullanımı (SwitchListTile)
                      SwitchListTile(
                        title: const Text("Sigara kullanıyor musunuz?"),
                        value: _smoke,
                        onChanged: (val) => setState(() => _smoke = val),
                        contentPadding: EdgeInsets.zero,
                      ),

                      // Eğer evetse => Slider görünsün
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: _smoke
                            ? Column(
                                key: const ValueKey("slider"),
                                children: [
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Günde sigara adedi"),
                                      Chip(
                                        label: Text("${_cigPerDay.toInt()}"),
                                      ),
                                    ],
                                  ),
                                  Slider(
                                    value: _cigPerDay,
                                    min: 0,
                                    max: 40,
                                    divisions: 40,
                                    label: _cigPerDay.toInt().toString(),
                                    onChanged: (val) =>
                                        setState(() => _cigPerDay = val),
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(key: ValueKey("bos")),
                      ),

                      const SizedBox(height: 16),

                      // Gönder butonu
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.send),
                          label: const Text("Bilgilerimi Gönder"),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Özet Container (gönderince en altta çıkar)
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: _summaryCard(),
                  crossFadeState: _showSummary
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Üst başlık kartı
  Widget _headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF7F7FD5), Color(0xFF86A8E7), Color(0xFF91EAE4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            offset: const Offset(0, 6),
            color: Colors.black.withOpacity(0.12),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Formu Doldurunuz",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Ad-Soyad, Cinsiyet, Reşitlik, Sigara bilgisi ve (varsa) günlük adet",
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // Özet kartı (gönderince görünür)
  Widget _summaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(0.06),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline),
              SizedBox(width: 8),
              Text(
                "Gönderilen Bilgiler",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const Divider(height: 18),
          _infoRow("Ad Soyad", _nameCtrl.text.trim()),
          _infoRow("Cinsiyet", _gender ?? "-"),
          _infoRow("Reşit mi?", _isAdult ? "Evet" : "Hayır"),
          _infoRow(
            "Sigara",
            _smoke ? "Evet (${_cigPerDay.toInt()} adet/gün)" : "Hayır",
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(title, style: const TextStyle(color: Colors.black54)),
          ),
          const Text(":  "),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
