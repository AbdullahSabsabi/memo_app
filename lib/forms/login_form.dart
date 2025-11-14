import 'package:reactive_forms/reactive_forms.dart';

final formLogin = FormGroup({
  'email': FormControl<String>(
    validators: [Validators.required, Validators.email],
  ),
  'password': FormControl<String>(
    validators: [Validators.required, Validators.minLength(6)],
  ),
});

final formForgot = FormGroup({
  'email': FormControl<String>(
    validators: [Validators.required, Validators.email],
  ),
});
