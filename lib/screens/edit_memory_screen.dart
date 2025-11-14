import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memo/constant.dart';
import 'package:memo/functions/custom_input_decoration_memory.dart';
import 'package:memo/models/memory_model.dart';
import 'package:memo/reiverpod/memory_riverpod.dart';
import 'package:reactive_forms/reactive_forms.dart';

class EditMemoryScreen extends ConsumerStatefulWidget {
  EditMemoryScreen({super.key, required, required this.memory});
  final Memory memory;

  @override
  ConsumerState<EditMemoryScreen> createState() => _EditMemoryScreenState();
}

class _EditMemoryScreenState extends ConsumerState<EditMemoryScreen> {
  late final FormGroup formEdit;

  @override
  void initState() {
    super.initState();
    formEdit = FormGroup({
      'title': FormControl<String>(
        value: widget.memory.title,
        validators: [Validators.required],
      ),
      'date': FormControl<DateTime>(
        value: DateTime.now(),
        validators: [Validators.required],
      ),
      'content': FormControl<String>(
        value: widget.memory.content,
        validators: [Validators.required],
      ),
    });
  }

  void _submitMemory() {
    if (formEdit.valid) {
      final String title = formEdit.control('title').value as String;
      final String content = formEdit.control('content').value as String;
      final DateTime date = formEdit.control('date').value as DateTime;

      final updatedMemory = Memory(
        id: widget.memory.id,
        title: title,
        content: content,
        date: date,
      );

      ref.read(memoryListProvider.notifier).updateMemory(updatedMemory);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Memory updated successfully!'),
        ),
      );

      Navigator.pop(context);
    } else {
      formEdit.markAllAsTouched();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, title: Text('Back')),

      body: ReactiveForm(
        formGroup: formEdit,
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
                  style: TextStyle(fontWeight: FontWeight.w600),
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
