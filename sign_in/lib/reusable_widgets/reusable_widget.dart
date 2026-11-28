import 'package:flutter/material.dart';

Image logoWidget(String imagesName) {
    return Image.asset(
      imagesName,
      fit:BoxFit.fitWidth,
      width: 200,
      height: 260,
    
    );
  }

  TextField reusableTexField(String text, IconData icon, bool ispasswordType,
  TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: ispasswordType,
      enableSuggestions: !ispasswordType,
      autocorrect: !ispasswordType,
      cursorColor: Colors.white,
      style: TextStyle(color: Colors.white.withOpacity(0.9)),
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: Colors.white70,
        ),
        labelText: text,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
        filled: true,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        fillColor: Colors.white.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(width: 0, style: BorderStyle.none)),
        ),
        keyboardType: ispasswordType
            ? TextInputType.visiblePassword
            : TextInputType.emailAddress,
    );
  }
  
  Container signinSignUpButton(
    BuildContext context, bool isLogin, Function onTop) {
      return Container(
        width: MediaQuery.of(context).size.width,
        height: 50,
        margin: const EdgeInsets.fromLTRB(0, 10, 0, 20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99)),
        child: ElevatedButton(
          onPressed: () {
            onTop();
          },
         child: Text(
  isLogin ? 'LOG IN' : 'SIGN UP',
  style: const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  ),
),
style: ButtonStyle(
  backgroundColor: MaterialStateProperty.resolveWith<Color>(
    (states) {
      if (states.contains(MaterialState.pressed)) {
        return Colors.blue.shade900;
      }

      return Colors.blue;
    }),
    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    )
  
),
  ),
      );
    }
  