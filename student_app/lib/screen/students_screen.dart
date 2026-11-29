
import 'package:flutter/material.dart';
import '../services/students_service.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  late Future<List<dynamic>> students;

  @override
  void initState() {
    super.initState();
    students = getStudents();
  }

  void refreshStudents() {
    setState(() {
      students = getStudents();
    });
  }

  // Бүртгэх болон засах цонх
  Future<void> showStudentForm([Map<String, dynamic>? student]) async {
    final cabinets = await getCabinets();

    final name = TextEditingController(
      text: student?['stName']?.toString() ?? '',
    );
    final ovog = TextEditingController(
      text: student?['stOvog']?.toString() ?? '',
    );
    final code = TextEditingController(
      text: student?['stcode']?.toString() ?? '',
    );
    final address = TextEditingController(
      text: student?['geriinHayg']?.toString() ?? '', 
    );

    DateTime? selectedDate;

    if (student != null && student['tursunOgnoo'] != null) {
      selectedDate = DateTime.tryParse(
        student['tursunOgnoo'].toString(),
      );
    }

    int? selectedCabinet;

    if (student != null) {
      selectedCabinet = int.tryParse(
        student['ccode'].toString(),
      );
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                student == null ? 'Оюутан бүртгэх' : 'Мэдээлэл засах',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Нэр',
                      ),
                    ),
                    TextField(
                      controller: ovog,
                      decoration: const InputDecoration(
                        labelText: 'Овог',
                      ),
                    ),
                    
                    TextField(
                      controller: code,
                      maxLength: 8,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Оюутны код',
                        hintText: 'SW24D022',
                        counterText: '',
                      ),
                    ),


                    // Dropdown
                    DropdownButtonFormField<int>(
                      value: cabinets.any(
                        (c) => c['id'] == selectedCabinet,
                      ) ? selectedCabinet : null,
                      decoration: const InputDecoration(
                        labelText: 'Анги сонгох',
                      ),
                      items: cabinets.map((cabinet) {
                        return DropdownMenuItem<int>(
                          value: cabinet['id'],
                          child: Text(cabinet['className'].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedCabinet = value;
                        });
                      },
                    ),

                    TextField(
                      controller: address,
                      decoration: const InputDecoration(
                        labelText: 'Гэрийн хаяг',
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Төрсөн огноо сонгох
                    ListTile(
                      title: Text(
                        selectedDate == null
                            ? 'Төрсөн огноо сонгох'
                            : '${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day}',
                      ),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? DateTime(2005),
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                        );

                        if (date != null) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Болих'),
                ),

                ElevatedButton(
                  onPressed: () async {

                      final studentCode = code.text.trim().toUpperCase();

                      if (!RegExp(r'^[A-Z]{2}\d{2}[A-Z]\d{3}$')
                          .hasMatch(studentCode)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Код SW24D022 хэлбэртэй 8 тэмдэгт байх ёстой!',
                            ),
                          ),
                        );
                        return;
                      }

                    if (name.text.isEmpty ||
                        ovog.text.isEmpty ||
                        studentCode.isEmpty ||
                        address.text.isEmpty ||
                        selectedCabinet == null ||
                        selectedDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Бүх мэдээллийг бөглөнө үү'),
                        ),
                      );
                      return;
                    }

                    final data = {
                      'stName': name.text,
                      'stOvog': ovog.text,
                      'stcode': studentCode,
                      'ccode': selectedCabinet,
                      'geriinHayg': address.text,
                      'tursunOgnoo': selectedDate!.toIso8601String(),
                    };

                    try {
                      if (student == null) {
                        await addStudent(data);
                      } else {
                        await updateStudent(
                          student['id'],
                          data,
                        );
                      }

                      if (!context.mounted) return;

                      Navigator.pop(context);
                      refreshStudents();
                    } catch (e) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Алдаа: $e')),
                      );
                    }
                  },
                  child: const Text('Хадгалах'),
                ),
              ],
            );
          },
        );
      },
    );

    name.dispose();
    ovog.dispose();
    code.dispose();
    address.dispose();
  }

  // Устгах
  Future<void> removeStudent(int id) async {
    try {
      await deleteStudent(id);
      refreshStudents();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Оюутан устгагдлаа')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Алдаа: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Оюутны мэдээлэл'),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => showStudentForm(),
        child: const Icon(Icons.add),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: students,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Алдаа: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Оюутан байхгүй байна'),
            );
          }

          final studentList = snapshot.data!;

          return ListView.builder(
            itemCount: studentList.length,
            itemBuilder: (context, index) {
              final student = studentList[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(student['stName'].toString()),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Овог: ${student['stOvog']}'),
                      Text('Код: ${student['stcode']}'),
                      Text('Анги ID: ${student['ccode']}'),
                      Text('Хаяг: ${student['geriinHayg']}'),
                      Text('Төрсөн огноо: ${student['tursunOgnoo']}'),
                    ],
                  ),

                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        showStudentForm(
                          Map<String, dynamic>.from(student),
                        );
                      } else if (value == 'delete') {
                        removeStudent(student['id']);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Засах'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Устгах'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
