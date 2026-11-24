import 'package:flutter/material.dart';
import 'api_service.dart';
import 'signup_page.dart';
import 'student_home.dart';
import 'admin_home.dart';
import 'driver_home.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreyBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: darkRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  size: 64,
                  color: darkRed,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "UFTB Smart Bus Tracker",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkRed,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Sign in to continue",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 28),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 4,
                shadowColor: Colors.black12,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: "Email",
                          prefixIcon: const Icon(Icons.email_outlined, color: darkRed),
                          filled: true,
                          fillColor: lightGreyBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: "Password",
                          prefixIcon: const Icon(Icons.lock_outline, color: darkRed),
                          filled: true,
                          fillColor: lightGreyBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: darkRed,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () async {
                            String email = emailController.text.trim();
                            String password = passwordController.text.trim();

                            if (email.isEmpty || password.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Please enter both email and password."),
                                ),
                              );
                              return;
                            }

                            var response = await ApiService.login(
                              email: email,
                              password: password,
                            );

                            if (!context.mounted) return;

                            if (response['success'] == true) {
                              var userData = response['user'];
                              String userRole =
                              userData['role'].toString().toLowerCase();

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Welcome, ${userData['name']}!"),
                                ),
                              );

                             if (userRole == 'student') {
                              Navigator.pushReplacement(
                              context,
                               MaterialPageRoute(
                               builder: (context) => StudentHome(
                               studentName: userData['name'] ?? 'Student',
                               studentEmail: userData['email'] ?? '',
                                  ),
                                 ),
                             );
                            } else if (userRole == 'driver') {
                             Navigator.pushReplacement(
                               context,
                               MaterialPageRoute(
                               builder: (context) => DriverHome(driverId: userData['id']),
                               ),
                               );
                               } else if (userRole == 'admin') {
                               Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                builder: (context) => AdminHome(
                                adminName: userData['name'] ?? 'System Administrator',
                                adminEmail: userData['email'] ?? 'admin@uftb.ac.bd',
                               ),
                               ),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    response['message'] ?? "Login Failed",
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text(
                            "Login",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SignupPage(),
                            ),
                          );
                        },
                        child: const Text(
                          "Don't have an account? Sign Up",
                          style: TextStyle(
                            color: darkRed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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












