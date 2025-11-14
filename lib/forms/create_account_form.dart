import 'package:reactive_forms/reactive_forms.dart';

final formCreateAccount = FormGroup(
  {
    'email': FormControl<String>(
      validators: [Validators.required, Validators.email],
    ),
    'userName': FormControl<String>(
      validators: [Validators.required, Validators.minLength(3)],
    ),
    'password': FormControl<String>(
      validators: [Validators.required, Validators.minLength(6)],
    ),
    'confirmPassword': FormControl<String>(validators: [Validators.required]),
    'check': FormControl<bool>(validators: [Validators.required]),
  },
  validators: [Validators.mustMatch('password', 'confirmPassword')],
);
