import 'package:flutter/material.dart';
import 'api_service.dart';
import 'login_page.dart';

class SignupPage extends StatelessWidget {
  SignupPage({super.key});

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final roleController = TextEditingController();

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
                  Icons.app_registration_rounded,
                  size: 64,
                  color: darkRed,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkRed,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Sign up to get started",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),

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
                        controller: nameController,
                        decoration: InputDecoration(
                          // Name Field
                          hintText: "Name",
                          prefixIcon: const Icon(Icons.person_outline, color: darkRed),
                          filled: true,
                          fillColor: lightGreyBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Email Field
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
                      const SizedBox(height: 14),

                      // Password Field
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
                      const SizedBox(height: 14),

                      // Age Field
                      TextField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "Age",
                          prefixIcon: const Icon(Icons.cake_outlined, color: darkRed),
                          filled: true,
                          fillColor: lightGreyBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Role Field
                      TextField(
                        controller: roleController,
                        decoration: InputDecoration(
                          hintText: "Role (student, driver, admin)",
                          prefixIcon: const Icon(Icons.badge_outlined, color: darkRed),
                          filled: true,
                          fillColor: lightGreyBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Sign Up Button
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
                            String name = nameController.text.trim();
                            String email = emailController.text.trim();
                            String password = passwordController.text.trim();
                            int age = int.tryParse(ageController.text.trim()) ?? 0;
                            String role = roleController.text.trim().toLowerCase();

                            if (name.isEmpty || email.isEmpty || password.isEmpty || role.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Please fill in all fields correctly."),
                                ),
                              );
                              return;
                            }

                            // API Call
                            var response = await ApiService.signup(
                              name: name,
                              email: email,
                              password: password,
                              age: age,
                              role: role,
                            );

                            if (!context.mounted) return;

                            if (response['success'] == true) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(response['message'] ?? "Signup Successful"),
                                ),
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => LoginPage()),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(response['message'] ?? "Signup Failed"),
                                ),
                              );
                            }
                          },
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Navigate to Login Link
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Already have an account? Login",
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

































// import 'package:flutter/material.dart';
// import 'api_service.dart'; // DatabaseHelper-এর বদলে ApiService ইম্পোর্ট করা হলো
// import 'login_page.dart';
//
// class SignupPage extends StatelessWidget {
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final nameController = TextEditingController();
//   final ageController = TextEditingController();
//   final roleController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.purple.shade50,
//       body: Center(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 Icon(Icons.app_registration, size: 80, color: Colors.purple),
//                 SizedBox(height: 10),
//                 Text(
//                   "Create Account",
//                   style: TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.purple,
//                   ),
//                 ),
//                 SizedBox(height: 30),
//                 Card(
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   elevation: 8,
//                   child: Padding(
//                     padding: EdgeInsets.all(20),
//                     child: Column(
//                       children: [
//                         TextField(
//                           controller: nameController,
//                           decoration: InputDecoration(
//                             hintText: "Full Name",
//                             prefixIcon: Icon(Icons.person),
//                             filled: true,
//                             fillColor: Colors.purple.withOpacity(0.1),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(15),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 15),
//                         TextField(
//                           controller: emailController,
//                           decoration: InputDecoration(
//                             hintText: "Email",
//                             prefixIcon: Icon(Icons.email),
//                             filled: true,
//                             fillColor: Colors.purple.withOpacity(0.1),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(15),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 15),
//                         TextField(
//                           controller: passwordController,
//                           obscureText: true,
//                           decoration: InputDecoration(
//                             hintText: "Password",
//                             prefixIcon: Icon(Icons.lock),
//                             filled: true,
//                             fillColor: Colors.purple.withOpacity(0.1),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(15),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 15),
//                         TextField(
//                           controller: ageController,
//                           keyboardType: TextInputType.number,
//                           decoration: InputDecoration(
//                             hintText: "Age",
//                             prefixIcon: Icon(Icons.cake),
//                             filled: true,
//                             fillColor: Colors.purple.withOpacity(0.1),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(15),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 15),
//                         TextField(
//                           controller: roleController,
//                           decoration: InputDecoration(
//                             hintText: "Role (e.g. student, driver)",
//                             prefixIcon: Icon(Icons.badge),
//                             filled: true,
//                             fillColor: Colors.purple.withOpacity(0.1),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(15),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 25),
//                         SizedBox(
//                           width: double.infinity,
//                           height: 50,
//                           child: ElevatedButton(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.purple,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(15),
//                               ),
//                             ),
//                             onPressed: () async {
//                               // টেক্সট ফিল্ড থেকে ডেটা নেওয়া
//                               String name = nameController.text.trim();
//                               String email = emailController.text.trim();
//                               String password = passwordController.text.trim();
//                               int age = int.tryParse(ageController.text.trim()) ?? 0;
//                               String role = roleController.text.trim().toLowerCase();
//
//                               // ফিল্ড খালি থাকলে ওয়ার্নিং দেওয়া
//                               if (name.isEmpty || email.isEmpty || password.isEmpty || role.isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text("সবগুলো ফিল্ড সঠিকভাবে পূরণ করুন")),
//                                 );
//                                 return;
//                               }
//
//                               // Node.js Backend API কল করা
//                               var response = await ApiService.signup(
//                                 name: name,
//                                 email: email,
//                                 password: password,
//                                 age: age,
//                                 role: role,
//                               );
//
//                               if (response['success'] == true) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text(response['message'] ?? "Signup Successful")),
//                                 );
//                                 Navigator.pushReplacement(
//                                   context,
//                                   MaterialPageRoute(builder: (context) => LoginPage()),
//                                 );
//                               } else {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text(response['message'] ?? "Signup Failed")),
//                                 );
//                               }
//                             },
//                             child: Text(
//                               "Sign Up",
//                               style: TextStyle(fontSize: 18, color: Colors.white),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         TextButton(
//                           onPressed: () {
//                             Navigator.pop(context);
//                           },
//                           child: Text(
//                             "Already have an account? Login",
//                             style: TextStyle(color: Colors.purple),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
