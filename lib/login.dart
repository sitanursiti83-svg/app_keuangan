import 'package:app_keuangan/db_helper.dart';
import 'package:app_keuangan/main_page.dart';
import 'package:flutter/material.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool isLogin = true;
  // controllers:
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  // ignore: non_constant_identifier_names
  final TextEditingController _konfirmasi_password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0), 
          child: Column(
            children: [
              Image.asset('images/banner.jpeg'),
              SizedBox(height: 70), 
              TextField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: 'Username',
                  icon: Icon(Icons.person),
                ),
              ),
              SizedBox(height: 30), 
              TextField(
                controller: _password,
                obscureText: true, 
                decoration: InputDecoration(
                  labelText: 'Password',
                  icon: Icon(Icons.lock),
                ),
              ),
              
              //Menambahkan field konfirmasi password
              if(isLogin==false)...[
                SizedBox(height: 30),
                TextField(
                  controller: _konfirmasi_password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi password',
                    icon: Icon(Icons.lock),
                  ),
                ),
              ],
              SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue, 
                  foregroundColor: Colors.white,      
                ),
                child: Text(isLogin?'Login':'Registrasi'),
                onPressed: () async {
                  DbHelper db = DbHelper();
                  if (isLogin) {
                    final loginSukses = await db.checkLogin(_username.text, _password.text);
                    if (!mounted) return;

                    if (loginSukses) {
                      const snackBar = SnackBar(content: Text('Login Berhasil'));
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MainPage()),
                      );
                    } else {
                      const snackBar = SnackBar(
                        content: Text('Username atau Password salah'),
                        backgroundColor: Colors.redAccent,
                        duration: Duration(seconds: 2),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    }
                  } else {
                    if (_password.text == _konfirmasi_password.text && _username.text.isNotEmpty) {
                      await db.register(_username.text, _password.text);
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Regitrasi Berhasil! Anda sudah bisa login'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );

                      setState(() {
                        isLogin = true;
                      });
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Regitrasi Gagal! Pastikan Nama dan Password sesuai ketentuan'),
                          backgroundColor: Colors.redAccent,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
              ),
              SizedBox(height: 30,),
              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                  });
                },
                child: Text(
                  isLogin? 'Belum punya akun? Registrasi'
                  : ' Sudah punya akun? Masuk'
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}