import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
  import 'package:sign_in/screens/home_screen.dart';
import 'package:sign_in/reusable_widgets/reusable_widget.dart';
import 'package:sign_in/utils/color_utils.dart';
import 'package:sign_in/utils/auth_errors.dart';
import 'package:sign_in/services/user_service.dart';


class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _passwordTextController = TextEditingController();
  final TextEditingController _emailTextController = TextEditingController();
  final TextEditingController _userNameTextController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
  backgroundColor: Colors.transparent,
  elevation: 0,
  iconTheme: const IconThemeData(color: Colors.white),
  title: const Text(
    'Sign Up',
    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
  ),
),
body: Container(
  width: MediaQuery.of(context).size.width,
  height: MediaQuery.of(context).size.height,
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [
        hexStringToColor("0A1F44"), // deep navy
        hexStringToColor("1565C0"), // mid blue
        hexStringToColor("42A5F5"), // light blue
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  ),
  child: SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 120, 20, 0),
      child: Column(
        children: <Widget>[
          const SizedBox(
            height: 20,
          ),
          reusableTexField("Enter UserName", Icons.person_outline, false,
             _userNameTextController),
             const SizedBox(
              height: 20,
             ),
             reusableTexField("Enter Email Id", Icons.person_outline, false,
                _emailTextController),
             const SizedBox(
              height: 20,
             ),
             reusableTexField("Enter Password", Icons.lock_outline, true,
               _passwordTextController),
             const SizedBox(
              height: 20,
             ),
             signinSignUpButton(context, false, () async {
  try {
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: _emailTextController.text.trim(),
  password: _passwordTextController.text,
);
final user = cred.user;
if (user != null) {
  final name = _userNameTextController.text.trim();
  await user.updateDisplayName(name);
  await UserService.createProfile(user, name);
}
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  } on FirebaseAuthException catch (e) {
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(authErrorMessage(e.code))),
  );
} catch (e) {
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Something went wrong. Please try again.')),
  );
}
}),

          // your fields and button go here
        ],
      ),
    ),
  ),
),
    );
  }
}