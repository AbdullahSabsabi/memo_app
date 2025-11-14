import 'package:flutter/material.dart';
import 'package:memo/constant.dart';
import 'package:memo/functions/custom_input_decoration_memory.dart';
import 'package:memo/reiverpod/memory_riverpod.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateMemoryScreen extends ConsumerStatefulWidget {
  const CreateMemoryScreen({super.key});

  @override
  ConsumerState<CreateMemoryScreen> createState() => _CreateMemoryScreenState();
}

class _CreateMemoryScreenState extends ConsumerState<CreateMemoryScreen> {
  late final FormGroup formAdd;

  @override
  void initState() {
    super.initState();
    formAdd = FormGroup({
      'title': FormControl<String>(validators: [Validators.required]),
      'date': FormControl<DateTime>(
        value: DateTime.now(),
        validators: [Validators.required],
      ),
      'content': FormControl<String>(validators: [Validators.required]),
    });
  }

  void _submitMemory() {
    if (formAdd.valid) {
      final String title = formAdd.control('title').value as String;
      final String content = formAdd.control('content').value as String;
      final DateTime date = formAdd.control('date').value as DateTime;

      ref
          .read(memoryListProvider.notifier)
          .addMemory(title: title, content: content, date: date);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('memory saved'),
        ),
      );

      Navigator.pop(context);

      formAdd.reset();
    } else {
      formAdd.markAllAsTouched();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(children: [Icon(Icons.arrow_back), Text('  Back')]),
        automaticallyImplyLeading: false,
      ),

      body: ReactiveForm(
        formGroup: formAdd,
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ReactiveTextField(
                formControlName: 'title',
                decoration: inputDecorationMemory(hint: 'Set an Title'),
                validationMessages: {
                  ValidationMessage.required: (error) => 'required',
                },
              ),
              const SizedBox(height: 15),

              _buildDateField(),

              const SizedBox(height: 15),

              Expanded(
                child: ReactiveTextField(
                  formControlName: 'content',
                  keyboardType: TextInputType.multiline,
                  maxLines: 30,
                  decoration: inputDecorationMemory(hint: 'Type your Thouts'),
                  validationMessages: {
                    ValidationMessage.required: (error) => 'required',
                  },
                ),
              ),
              SizedBox(height: 15),

              ReactiveFormConsumer(
                builder: (context, form, child) {
                  return ElevatedButton(
                    onPressed: _submitMemory,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return ReactiveDatePicker<DateTime>(
      formControlName: 'date',
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, picker, child) {
        return InkWell(
          onTap: picker.showPicker,
          child: InputDecorator(
            decoration: InputDecoration(
              hintStyle: const TextStyle(color: Colors.black),

              filled: true,
              fillColor: KprimaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide.none,
              ),
            ),
            child: Text(
              picker.value != null
                  ? MaterialLocalizations.of(
                      context,
                    ).formatCompactDate(picker.value!)
                  : 'Select Date',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        );
      },
    );
  }
}
