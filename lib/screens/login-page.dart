import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../constants/app-icons.dart';
import '../models/users.dart';
import '../providers/authNotifier-provider.dart';
import '../services/auth-services.dart';
import '../utils/responsive.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool rememberMe = false;
  Users _users = new Users();
  Authentication _authentication = new Authentication();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool showPassword = true;

  void toast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      textColor: Colors.white,
      toastLength: Toast.LENGTH_SHORT,
      backgroundColor: Colors.grey,
      gravity: ToastGravity.BOTTOM,
    );
  }

  // submit form
  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      isLoading = true; // Start loading
    });

    AuthNotifier authNotifier = Provider.of<AuthNotifier>(context, listen: false);

    // Email validation
    RegExp regExp = RegExp(r'^([a-zA-Z0-9_\-\.]+)@([a-zA-Z0-9_\-\.]+)\.([a-zA-Z]{2,5})$');
    if (!regExp.hasMatch(_users.email!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Geçerli bir e-posta adresi girin"),
        ),
      );
        setState(() {
          isLoading = false;
        });
      return;
    }

    // Password validation
    if (_users.password!.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Parola en az 6 karakter olmalıdır'),
        ),
      );
      setState(() {
        isLoading = false;
      });
      return;
    }

    try{
      // Attempt login
      _authentication.login(_users, authNotifier, context, () {});
    }catch (e) {
      print("Login failed: $e");
    } finally {
      setState(() {
        isLoading = false; // Stop loading in all cases
      });
    }

  }

  @override
  void initState() {
    super.initState();

    // Initialize auth notifier with current user state
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authNotifier = Provider.of<AuthNotifier>(context, listen: false);
      final auth = Authentication();

      // Check if user is already logged in with Firebase
      User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        // User is logged in with Firebase, initialize the notifier
        await auth.initializeCurrentUser(authNotifier, context);
      } else {
        // User is not logged in, ensure clean state
        authNotifier.clearAllData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = Provider.of<AuthNotifier>(context);

    // If user is already logged in and has a role, redirect them
    if (authNotifier.user != null && authNotifier.userDetails != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        //_authentication.navigateBasedOnRole(context, authNotifier.userDetails?.role);
      });
    }

    final isDesktop = Responsive.isLargeScreen(context);
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.green,
      body: Responsive(
        mobile: Container(
          height: height,
          margin: EdgeInsets.symmetric(
              horizontal: Responsive.isSmallScreen(context)
                  ? height * 0.05
                  : height * 0.05),
          //color: Colors.black,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: height * 0.2),
                  Center(
                    child: Text(' Giriş',
                      style: GoogleFonts.lato(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontSize: 28.0,
                      ),
                    ),
                  ),
                  /*SizedBox(height: height * 0.02),
                          Text('Hey, Enter your details to get sign in \nto your account.',
                            style: ralewayStyle.copyWith(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textColor,
                            ),
                          ),*/
                  SizedBox(height: height * 0.064),
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: SelectableText(
                      'E-Posta',
                      style: GoogleFonts.lato(
                        fontSize: 12.0,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Container(
                    height: 50.0,
                    width: width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      color: Colors.white,
                    ),
                    child: TextFormField(
                      style: GoogleFonts.lato(
                        fontWeight: FontWeight.w400,
                        color: Colors.blue,
                        fontSize: 12.0,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: IconButton(
                          onPressed: () {},
                          icon: Image.asset(AppIcons.emailIcon),
                        ),
                        contentPadding:
                        const EdgeInsets.only(top: 16.0),
                        hintText: 'E-Posta',
                        hintStyle: GoogleFonts.lato(
                          fontWeight: FontWeight.w400,
                          color: Colors.blueAccent.withOpacity(0.5),
                          fontSize: 12.0,
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Bu alan zorunlu';
                        } else {
                          return null;
                        }
                      },
                      onSaved: (newvalue) {
                        _users.email = newvalue;
                      },
                      autovalidateMode:
                      AutovalidateMode.onUserInteraction,
                    ),
                  ),
                  SizedBox(height: height * 0.014),
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: SelectableText(
                      'Parola',
                      style: GoogleFonts.lato(
                        fontSize: 12.0,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Container(
                    height: 50.0,
                    width: width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      color: Colors.white,
                    ),
                    child: TextFormField(
                      style: GoogleFonts.lato(
                        fontWeight: FontWeight.w400,
                        color: Colors.blueAccent,
                        fontSize: 12.0,
                      ),
                      obscureText: showPassword,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        suffixIcon: IconButton(
                            icon: Icon(
                              (showPassword)
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                showPassword = !showPassword;
                              });
                            }),
                        prefixIcon: IconButton(
                          onPressed: () {},
                          icon: Image.asset(AppIcons.lockIcon),
                        ),
                        contentPadding:
                        const EdgeInsets.only(top: 16.0),
                        hintText: 'Parola',
                        hintStyle: GoogleFonts.lato(
                          fontWeight: FontWeight.w400,
                          color: Colors.blueAccent.withOpacity(0.5),
                          fontSize: 12.0,
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Bu alan zorunlu';
                        } else {
                          return null;
                        }
                      },
                      autovalidateMode:
                      AutovalidateMode.onUserInteraction,
                      onSaved: (newvalue) {
                        _users.password = newvalue;
                      },
                    ),
                  ),
                  SizedBox(height: height * 0.05),
                  Center(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          //Navigator.push(context, MaterialPageRoute(builder: (context) => MyHomePage()));
                          _submitForm();
                        },
                        borderRadius: BorderRadius.circular(16.0),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 45.0, vertical: 11.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.0),
                            color: Colors.white,
                          ),
                          child: isLoading
                              ? Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding:
                                const EdgeInsets.all(8.0),
                                child: Text(
                                  "Yükleniyor...",
                                  style: TextStyle(
                                      color: Colors.white),
                                ),
                              ),
                              CircularProgressIndicator(
                                color: Color(0xff161f46),
                                backgroundColor: Colors.white,
                              ),
                            ],
                          )
                              : Text(
                            'Giriş Yap',
                            style: GoogleFonts.lato(
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        tablet: SizedBox(
          height: height,
          width: width,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Responsive.isSmallScreen(context)
                  ? const SizedBox()
                  : Expanded(
                child: Container(
                  height: height,
                  color: Color(0xff161f46),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SelectableText(
                        'CORDEL',
                        style: GoogleFonts.monoton(
                          fontSize: 34.0,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SelectableText(
                        'ENERJİ',
                        style: GoogleFonts.monoton(
                          fontSize: 34.0,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SelectableText("RENEWEBLE ENERGY",
                          style: TextStyle(
                              color: Colors.white, fontSize: 18)),
                      SelectableText("TECHNOLOGY",
                          style: TextStyle(
                              color: Colors.white, fontSize: 18)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: height,
                  margin: EdgeInsets.symmetric(
                      horizontal: Responsive.isSmallScreen(context)
                          ? height * 0.05
                          : height * 0.05),
                  color: Colors.green,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 40.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(height: height * 0.2),
                          RichText(
                            text: TextSpan(
                              children: [
                                /*TextSpan(
                                    text: 'Let’s',
                                    style: ralewayStyle.copyWith(
                                      fontSize: 25.0,
                                      color: AppColors.blueDarkColor,
                                      fontWeight: FontWeight.normal,
                                    )),*/
                                TextSpan(
                                  text: ' Giriş',
                                  style: GoogleFonts.lato(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontSize: 25.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          /*SizedBox(height: height * 0.02),
                          Text('Hey, Enter your details to get sign in \nto your account.',
                            style: ralewayStyle.copyWith(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textColor,
                            ),
                          ),*/
                          SizedBox(height: height * 0.064),
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: SelectableText(
                              'E-Posta',
                              style: GoogleFonts.lato(
                                fontSize: 12.0,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Container(
                            height: 50.0,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.0),
                              color: Colors.white,
                            ),
                            child: TextFormField(
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.w400,
                                color: Colors.blueAccent,
                                fontSize: 12.0,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                prefixIcon: IconButton(
                                  onPressed: () {},
                                  icon: Image.asset(AppIcons.emailIcon),
                                ),
                                contentPadding:
                                    const EdgeInsets.only(top: 16.0),
                                hintText: 'E-Posta',
                                hintStyle: GoogleFonts.lato(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.blueAccent.withOpacity(0.5),
                                  fontSize: 12.0,
                                ),
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Bu alan zorunlu';
                                } else {
                                  return null;
                                }
                              },
                              onSaved: (newvalue) {
                                _users.email = newvalue;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            ),
                          ),
                          SizedBox(height: height * 0.014),
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: SelectableText(
                              'Parola',
                              style: GoogleFonts.lato(
                                fontSize: 12.0,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Container(
                            height: 50.0,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.0),
                              color: Colors.white,
                            ),
                            child: TextFormField(
                              obscureText: showPassword,
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.w400,
                                color: Colors.blueAccent,
                                fontSize: 12.0,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                suffixIcon: IconButton(
                                    icon: Icon(
                                      (showPassword)
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        showPassword = !showPassword;
                                      });
                                    }),
                                prefixIcon: IconButton(
                                  onPressed: () {},
                                  icon: Image.asset(AppIcons.lockIcon),
                                ),
                                contentPadding:
                                    const EdgeInsets.only(top: 16.0),
                                hintText: 'Parola',
                                hintStyle: GoogleFonts.lato(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.blueAccent.withOpacity(0.5),
                                  fontSize: 12.0,
                                ),
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Bu alan zorunlu';
                                } else {
                                  return null;
                                }
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              onSaved: (newvalue) {
                                _users.password = newvalue;
                              },
                            ),
                          ),
                          SizedBox(height: height * 0.05),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _submitForm();
                              },
                              borderRadius: BorderRadius.circular(16.0),
                              child: Ink(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 45.0, vertical: 11.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.0),
                                  color: Colors.white,
                                ),
                                child: isLoading
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Yükleniyor...",
                                              style: TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                          CircularProgressIndicator(
                                            color: Color(0xff161f46),
                                            backgroundColor: Colors.white,
                                          ),
                                        ],
                                      )
                                    : Text(
                                        'Giriş',
                                        style: GoogleFonts.lato(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                          fontSize: 16.0,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        desktop: SizedBox(
          height: height,
          width: width,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Responsive.isSmallScreen(context)
                  ? const SizedBox()
                  : Expanded(
                      child: Container(
                        height: height,
                        color: Color(0xff161f46),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SelectableText(
                              'CORDEL',
                              style: GoogleFonts.monoton(
                                fontSize: 34.0,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SelectableText(
                              'ENERJİ',
                              style: GoogleFonts.monoton(
                                fontSize: 34.0,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SelectableText("RENEWEBLE ENERGY",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18)),
                            SelectableText("TECHNOLOGY",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18)),
                          ],
                        ),
                      ),
                    ),
              Expanded(
                child: Container(
                  height: height,
                  margin: EdgeInsets.symmetric(
                      horizontal: Responsive.isSmallScreen(context)
                          ? height * 0.2
                          : height * 0.2),
                  color: Colors.green,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 40.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: height * 0.2),
                          Center(
                            child: Text(
                              ' Giriş',
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontSize: 28.0,
                              ),
                            ),
                          ),
                          /*SizedBox(height: height * 0.02),
                          Text('Hey, Enter your details to get sign in \nto your account.',
                            style: ralewayStyle.copyWith(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textColor,
                            ),
                          ),*/
                          SizedBox(height: height * 0.064),
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: SelectableText(
                              'E-Posta',
                              style: GoogleFonts.lato(
                                fontSize: 12.0,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Container(
                            height: 50.0,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.0),
                              color: Colors.white,
                            ),
                            child: TextFormField(
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.w400,
                                color: Colors.blueAccent,
                                fontSize: 12.0,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                prefixIcon: IconButton(
                                  onPressed: () {},
                                  icon: Image.asset(AppIcons.emailIcon),
                                ),
                                contentPadding:
                                    const EdgeInsets.only(top: 16.0),
                                hintText: 'E-Poasta',
                                hintStyle: GoogleFonts.lato(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.blueAccent.withOpacity(0.5),
                                  fontSize: 12.0,
                                ),
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Bu alan zorunlu';
                                } else {
                                  return null;
                                }
                              },
                              onSaved: (newvalue) {
                                _users.email = newvalue;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            ),
                          ),
                          SizedBox(height: height * 0.014),
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: SelectableText(
                              'Parola',
                              style: GoogleFonts.lato(
                                fontSize: 12.0,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Container(
                            height: 50.0,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.0),
                              color: Colors.white,
                            ),
                            child: TextFormField(
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.w400,
                                color: Colors.blueAccent,
                                fontSize: 12.0,
                              ),
                              obscureText: showPassword,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                suffixIcon: IconButton(
                                    icon: Icon(
                                      (showPassword)
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        showPassword = !showPassword;
                                      });
                                    }),
                                prefixIcon: IconButton(
                                  onPressed: () {},
                                  icon: Image.asset(AppIcons.lockIcon),
                                ),
                                contentPadding:
                                    const EdgeInsets.only(top: 16.0),
                                hintText: 'Parola',
                                hintStyle: GoogleFonts.lato(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.blueAccent.withOpacity(0.5),
                                  fontSize: 12.0,
                                ),
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Bu alan Zorunlu';
                                } else {
                                  return null;
                                }
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              onSaved: (newvalue) {
                                _users.password = newvalue;
                              },
                            ),
                          ),
                          SizedBox(height: height * 0.05),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _submitForm();
                              },
                              borderRadius: BorderRadius.circular(16.0),
                              child: Ink(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 45.0, vertical: 11.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.0),
                                  color: Colors.white,
                                ),
                                child: isLoading
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Yükleniyor...",
                                              style: TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                          CircularProgressIndicator(
                                            color: Color(0xff161f46),
                                            backgroundColor: Colors.white,
                                          ),
                                        ],
                                      )
                                    : Center(
                                        child: Text(
                                          'Giriş Yap',
                                          style: GoogleFonts.lato(
                                            fontWeight: FontWeight.w700,
                                            color: Colors.black,
                                            fontSize: 16.0,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
