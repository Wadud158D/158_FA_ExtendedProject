import 'package:finalproject/Pages/signup_page.dart';
import 'package:flutter/material.dart';
import 'package:finalproject/auth/auth_service.dart';

import 'books_pages.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final authservice = AuthService();
  void login()async{
    final email= _emailController.text;
    final password= _passwordController.text;
      try{
        await authservice.SignInWithEmailPassword(email, password);
        if(mounted){
          ScaffoldMessenger.of(context,
          ).showSnackBar(SnackBar(content: Text('Login Successful')));
        }
        Navigator.push(context, MaterialPageRoute(builder: (context) =>  BookPage()));
      }catch(e){
        await authservice.SignInWithEmailPassword(email, password);
        if(mounted){
          ScaffoldMessenger.of(context,
          ).showSnackBar(SnackBar(content: Text('Error $e')));
      }
      }

  }
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body:Stack(
        children: [
          Positioned.fill(child: Image.asset("Images/934063.jpg",fit: BoxFit.cover,)   //ink oil and gesture detector
            ,),
          Positioned(
              top: 30,
              left: 10,
              child: IconButton(onPressed:(){
                Navigator.pop(context);
              }, icon: Icon(Icons.arrow_back_ios_new,color: Colors.white,))
          ),
          Center(
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 200,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: Colors.white70,
                        borderRadius:BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20)
                        )

                    ),
                    child: Column(
                      children: [
                        Text(style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown),
                          'Welcome',
                        ),
                        SizedBox(
                          height: 20,
                          width: 20,
                        ),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                              labelText: 'Email',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                              )
                          ),
                        ),
                        SizedBox(
                          height: 10,
                          width: 10,
                        ),
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 30,
                          width: 30,
                        ),
                        ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:Colors.brown,
                              foregroundColor: Colors.white,
                              minimumSize: Size(200, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(10),
                              ),
                            ),
                            onPressed: (){
                              login();
                            }, child:Text('Sign In')),
                        SizedBox(
                          height: 20,
                          width: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Dont have an account?'),
                            TextButton(onPressed: (){

                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => SignupPage()),
                              );
                            }, child: Text(
                              style: TextStyle(
                                color: Colors.brown,
                              ),
                                'Sign Up'))
                          ],
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
