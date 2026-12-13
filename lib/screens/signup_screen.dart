import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in/screens/verify_email_screen.dart';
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
  void dispose() {
    _passwordTextController.dispose();
    _emailTextController.dispose();
    _userNameTextController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    try {
      final name = _userNameTextController.text.trim();
      final email = _emailTextController.text.trim();

      if (name.length < 2 || email.isEmpty || _passwordTextController.text.length < 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter your name, a valid email and a password of at least 6 characters.')),
        );
        return;
      }

      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _passwordTextController.text,
      );

      final user = credential.user;
      if (user == null) {
        throw StateError('Firebase did not return the new account.');
      }

      await user.updateDisplayName(name);
      await UserService.createProfile(user, name);

      // Verification email is sent after the shared customer profile exists.
      // If sending fails, the verification screen lets the customer retry.
      try {
        await user.sendEmailVerification();
      } on FirebaseAuthException catch (error) {
        debugPrint('KizzPay verification email could not be sent: ${error.code}');
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const VerifyEmailScreen()),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(error.code))),
      );
    } catch (error) {
      debugPrint('KizzPay signup/profile setup failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your account was created, but setup could not finish. Please sign in again to retry.')),
      );
    }
  }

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
              hexStringToColor("0A1F44"),
              hexStringToColor("1565C0"),
              hexStringToColor("42A5F5"),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 120, 20, 24),
            child: Column(
              children: <Widget>[
                const SizedBox(height: 20),
                reusableTexField(
                  "Enter UserName",
                  Icons.person_outline,
                  false,
                  _userNameTextController,
                ),
                const SizedBox(height: 20),
                reusableTexField(
                  "Enter Email Id",
                  Icons.person_outline,
                  false,
                  _emailTextController,
                ),
                const SizedBox(height: 20),
                reusableTexField(
                  "Enter Password",
                  Icons.lock_outline,
                  true,
                  _passwordTextController,
                ),
                const SizedBox(height: 20),
                signinSignUpButton(context, false, _signUp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
