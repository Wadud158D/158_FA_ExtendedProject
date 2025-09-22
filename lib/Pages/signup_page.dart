import 'package:flutter/material.dart';
import 'package:finalproject/auth/auth_service.dart';
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final authservice = AuthService();
  void signup()async{
    final email= _emailController.text;
    final password= _passwordController.text;
    final confirmpassword = _confirmPasswordController.text;

    if (password != confirmpassword) {
      print("Password dont match");
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Password dont match')));
    }
      try{
        await authservice.SignupWithEmailPassword(email, password);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Signup Successful!')));
      }catch(e){
        if(mounted){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error $e')));
        }
      }


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset("Images/934063.jpg",fit: BoxFit.cover,)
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
                           controller:_emailController ,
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
                          height: 10,
                          width: 10,
                        ),
                        TextField(
                           controller: _confirmPasswordController,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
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
                              signup();
                            }, child:Text('Sign Up')),
                        SizedBox(
                          height: 20,
                          width: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('already have an account?'),
                            TextButton(onPressed: (){
                              Navigator.pop(context);
                            }, child: Text(
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.brown,
                                ),
                                'Sign In'))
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
