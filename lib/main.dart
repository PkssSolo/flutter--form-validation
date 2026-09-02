import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'واجب فلاتر - نموذج التحقق',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          primary: const Color(0xFF1565C0),
          secondary: const Color(0xFFFF8F00),
          error: const Color(0xFFD32F2F),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          foregroundColor: Colors.white,
          elevation: 3,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Color(0xFF90CAF9)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Color(0xFF90CAF9)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(
              color: Color(0xFFFF8F00),
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Color(0xFFD32F2F)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(
              color: Color(0xFFD32F2F),
              width: 2,
            ),
          ),
          labelStyle: TextStyle(color: Color(0xFF1565C0)),
          floatingLabelStyle: TextStyle(color: Color(0xFFFF8F00)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF8F00),
            foregroundColor: Colors.white,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF1565C0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return const Color(0xFF1565C0);
            }
            return null;
          }),
        ),
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return const Color(0xFFFF8F00);
            }
            return null;
          }),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return const Color(0xFFFF8F00);
            }
            return null;
          }),
          trackColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return const Color(0xFFFFCC80);
            }
            return null;
          }),
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: Color(0xFF1565C0),
          inactiveTrackColor: Color(0xFFBBDEFB),
          thumbColor: Color(0xFFFF8F00),
          overlayColor: Color(0x29FF8F00),
        ),
      ),
      home: const FormAssignmentPage(),
    );
  }
}

class FormAssignmentPage extends StatefulWidget {
  const FormAssignmentPage({super.key});

  @override
  State<FormAssignmentPage> createState() => _FormAssignmentPageState();
}

class _FormAssignmentPageState extends State<FormAssignmentPage> {
  // GlobalKey للتحقق من نموذج الـ Form
  final _formKey = GlobalKey<FormState>();

  // المتغيرات لتخزين القيمة والتحكم بالحالة (State)
  final TextEditingController _normalTextController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _requiredTextController = TextEditingController();

  bool _agreeTerms = false;
  String? _gender; // 'male' or 'female'
  bool _enableNotifications = false;
  double _experienceYears = 2; // القيمة من 0 إلى 10
  RangeValues _ageRange = const RangeValues(20, 40);
  String? _selectedCity;
  String? _selectedLanguage;

  // قائمة المدن واللغات
  final List<String> _cities = ['صنعاء', 'عدن', 'تعز', 'إب', 'الحديدة'];
  final List<String> _languages = ['العربية', 'English', 'Français'];

  // إعادة تعيين جميع الحقول للقيم الافتراضية
  void _resetForm() {
    _formKey.currentState?.reset();
    _normalTextController.clear();
    _emailController.clear();
    _phoneController.clear();
    _requiredTextController.clear();

    setState(() {
      _agreeTerms = false;
      _gender = null;
      _enableNotifications = false;
      _experienceYears = 2;
      _ageRange = const RangeValues(20, 40);
      _selectedCity = null;
      _selectedLanguage = null;
    });
  }

  // عرض نافذة AlertDialog بالبيانات المدخلة عند نجاح التحقق
  void _showSummaryDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('ملخص البيانات المدخلة'),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text('• نص عادي: ${_normalTextController.text}'),
              Text('• البريد: ${_emailController.text}'),
              Text('• الهاتف: ${_phoneController.text}'),
              Text('• حقل مطلوب: ${_requiredTextController.text}'),
              Text('• الموافقة على الشروط: ${_agreeTerms ? "نعم" : "لا"}'),
              Text('• الجنس: ${_gender ?? "غير محدد"}'),
              Text('• الإشعارات: ${_enableNotifications ? "مفعّلة" : "معطّلة"}'),
              Text('• سنوات الخبرة: ${_experienceYears.toInt()}'),
              Text('• نطاق العمر: من ${_ageRange.start.toInt()} إلى ${_ageRange.end.toInt()}'),
              Text('• المدينة: ${_selectedCity ?? "غير محددة"}'),
              Text('• اللغة: ${_selectedLanguage ?? "غير محددة"}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نموذج أدوات الإدخال والتحقق'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'نموذج أدوات الإدخال والتحقق',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // 1. TextField -> بدون تحقق
              TextField(
                controller: _normalTextController,
                decoration: const InputDecoration(
                  labelText: '1. نص عادي (بدون تحقق)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 2. TextFormField (البريد) -> يحتوي على @
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: '2. البريد الإلكتروني',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value != null && value.contains('@') ? null : 'بريد غير صحيح',
              ),
              const SizedBox(height: 16),

              // 3. TextFormField (الهاتف) -> 10 أرقام
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: '3. رقم الهاتف (10 أرقام)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value != null && value.length == 10 ? null : 'رقم غير صحيح',
              ),
              const SizedBox(height: 16),

              // 4. TextFormField -> لا يسمح بالقيم الفارغة
              TextFormField(
                controller: _requiredTextController,
                decoration: const InputDecoration(
                  labelText: '4. حقل مطلوب',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value != null && value.isNotEmpty ? null : 'مطلوب',
              ),
              const SizedBox(height: 16),

              // 5. Checkbox -> يجب أن يكون محدد
              FormField<bool>(
                initialValue: _agreeTerms,
                validator: (value) =>
                _agreeTerms == true ? null : 'وافق على الشروط',
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        title: const Text('5. الموافقة على الشروط والأحكام'),
                        value: _agreeTerms,
                        onChanged: (val) {
                          setState(() {
                            _agreeTerms = val ?? false;
                            state.didChange(_agreeTerms);
                          });
                        },
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Text(
                            state.errorText!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),

              // 6. Radio (الجنس) -> اختيار خيار واحد
              FormField<String>(
                validator: (value) =>
                _gender != null ? null : 'اختر الجنس',
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('6. الجنس:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text('ذكر'),
                              value: 'ذكر',
                              groupValue: _gender,
                              onChanged: (val) {
                                setState(() {
                                  _gender = val;
                                  state.didChange(_gender);
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text('أنثى'),
                              value: 'أنثى',
                              groupValue: _gender,
                              onChanged: (val) {
                                setState(() {
                                  _gender = val;
                                  state.didChange(_gender);
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Text(
                            state.errorText!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),

              // 7. Switch (إشعارات) -> بدون تحقق
              SwitchListTile(
                title: const Text('7. تفعيل الإشعارات (بدون تحقق)'),
                value: _enableNotifications,
                onChanged: (val) {
                  setState(() {
                    _enableNotifications = val;
                  });
                },
              ),
              const SizedBox(height: 8),

              // 8. Slider (خبرة) -> بين 0 و 10
              FormField<double>(
                validator: (value) =>
                _experienceYears >= 0 && _experienceYears <= 10 ? null : 'خارج النطاق',
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('8. سنوات الخبرة: ${_experienceYears.toInt()}'),
                      Slider(
                        value: _experienceYears,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: _experienceYears.round().toString(),
                        onChanged: (val) {
                          setState(() {
                            _experienceYears = val;
                            state.didChange(_experienceYears);
                          });
                        },
                      ),
                      if (state.hasError)
                        Text(state.errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),

              // 9. RangeSlider (العمر) -> البداية أصغر من النهاية
              FormField<RangeValues>(
                validator: (value) =>
                _ageRange.start < _ageRange.end ? null : 'نطاق غير صحيح',
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('9. نطاق العمر: من ${_ageRange.start.toInt()} إلى ${_ageRange.end.toInt()}'),
                      RangeSlider(
                        values: _ageRange,
                        min: 10,
                        max: 80,
                        divisions: 70,
                        labels: RangeLabels(
                          _ageRange.start.round().toString(),
                          _ageRange.end.round().toString(),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _ageRange = val;
                            state.didChange(_ageRange);
                          });
                        },
                      ),
                      if (state.hasError)
                        Text(state.errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // 10. DropdownButton (المدينة) -> اختيار مدينة
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: '10. المدينة',
                  border: OutlineInputBorder(),
                ),
                value: _selectedCity,
                items: _cities.map((city) {
                  return DropdownMenuItem(value: city, child: Text(city));
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedCity = val;
                  });
                },
                validator: (value) => value != null ? null : 'اختر مدينة',
              ),
              const SizedBox(height: 16),

              // 11. PopupMenuButton (اللغة) -> اختيار لغة
              FormField<String>(
                validator: (value) => _selectedLanguage != null ? null : 'اختر لغة',
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('11. اختر اللغة: ', style: TextStyle(fontSize: 16)),
                          PopupMenuButton<String>(
                            onSelected: (val) {
                              setState(() {
                                _selectedLanguage = val;
                                state.didChange(_selectedLanguage);
                              });
                            },
                            itemBuilder: (context) => _languages.map((lang) {
                              return PopupMenuItem(value: lang, child: Text(lang));
                            }).toList(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFF1565C0), width: 1.5),
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_selectedLanguage ?? 'اضغط للاختيار'),
                                  const Icon(Icons.arrow_drop_down),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            state.errorText!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // أزرار التحكم: إرسال وإعادة تعيين
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // تشغيل التحقق لجميع الحقول داخل Form
                        if (_formKey.currentState!.validate()) {
                          _showSummaryDialog();
                        }
                      },
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: const Text('إرسال', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      onPressed: _resetForm,
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: const Text('إعادة تعيين', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}