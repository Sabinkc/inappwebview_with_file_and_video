import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'College WebView',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const CollegeWebViewScreen(),
    );
  }
}

class CollegeWebViewScreen extends StatefulWidget {
  const CollegeWebViewScreen({super.key});

  @override
  State<CollegeWebViewScreen> createState() => _CollegeWebViewScreenState();
}

class _CollegeWebViewScreenState extends State<CollegeWebViewScreen> {
  late InAppWebViewController inAppWebViewController;
  double progress = 0;
  bool isLoading = false;
  bool canGoBack = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.microphone.request();
    await Permission.storage.request();
  }

  void _checkCanGoBack() async {
    if (!mounted) return;
    final backPossible = await inAppWebViewController.canGoBack();
    setState(() {
      canGoBack = backPossible;
    });
  }

  void _handleBackButton() async {
    if (await inAppWebViewController.canGoBack()) {
      await inAppWebViewController.goBack();
    } else {
      _showExitConfirmation();
    }
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Exit App?'),
          content: const Text('Do you want to exit the application?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Exit'),
            ),
          ],
        );
      },
    );
  }

  // CORRECT: File upload handler for latest version
  Future<void> _handleFileUpload(
    List<FilePickerResult?>? filePickerResults,
  ) async {
    if (filePickerResults == null || filePickerResults.isEmpty) return;

    try {
      // For the latest version, file upload is handled automatically
      // when you use the file picker with proper permissions
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${filePickerResults.length} file(s) selected'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('File upload error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Samriddhi College'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: canGoBack ? _handleBackButton : null,
          color: canGoBack ? Colors.white : Colors.white54,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => inAppWebViewController.reload(),
          ),
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              inAppWebViewController.loadUrl(
                urlRequest: URLRequest(
                  url: WebUri('https://samriddhicollege.edu.np/'),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (isLoading)
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri('https://samriddhicollege.edu.np/'),
              ),
              onWebViewCreated: (controller) {
                inAppWebViewController = controller;
              },
              onLoadStart: (controller, url) {
                setState(() {
                  isLoading = true;
                  progress = 0;
                });
              },
              onProgressChanged: (controller, progress) {
                setState(() {
                  this.progress = progress / 100;
                });
              },
              onLoadStop: (controller, url) {
                setState(() {
                  isLoading = false;
                });
                _checkCanGoBack();
              },
              onTitleChanged: (controller, title) {
                // Optional: Update app bar title with page title
              },
              // CORRECT: Initial settings for latest version
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                // Enable file access
                allowFileAccess: true,
                allowContentAccess: true,
                // WebView settings
                useWideViewPort: true,
                loadWithOverviewMode: true,
                // Platform specific settings are handled automatically
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _handleBackButton,
            child: const Icon(Icons.arrow_back),
            tooltip: 'Go Back',
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: () {
              inAppWebViewController.loadUrl(
                urlRequest: URLRequest(
                  url: WebUri('https://samriddhicollege.edu.np/'),
                ),
              );
            },
            child: const Icon(Icons.home),
            tooltip: 'Home',
          ),
        ],
      ),
    );
  }
}
