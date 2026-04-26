import 'package:flutter/material.dart';
// import  'MyProfile.dart';
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home Page")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/hvh.png",
              height: 150,
            ),
            SizedBox(height: 20),
            Text(
              "Welcome to Dashboard",
              style: TextStyle(fontSize: 20),
            ),

          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: const EdgeInsets.all(0),
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.green,
              ),
              child: UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: Colors.green),
                accountName: Text(
                  "Ramjan Ali",
                  style: TextStyle(fontSize: 18),
                ),
                accountEmail: Text("ra3939753@gmail.com"),
                currentAccountPictureSize: Size.square(50),
                currentAccountPicture: CircleAvatar(
                  //backgroundColor: Color.fromARGB(255, 165, 255, 137),
                  // child:Text("R",
                  //  style: TextStyle(fontSize: 30.0, color: Colors.blue),
                  // ),
                  backgroundImage: AssetImage("assets/amir.png"),

                ),
              ),
            ),
            // ListTile(
            //   leading: const Icon(Icons.person),
            //   title: const Text(' My Profile '),
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => MyProfile()),
            //     );
            //   },
            // ),
            ListTile(
              leading: const Icon(Icons.bus_alert),
              title: const Text(' My Bus'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_city),
              title: const Text('Live location'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.streetview),
              title: const Text('View Road'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text(' Edit Profile '),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('LogOut'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}