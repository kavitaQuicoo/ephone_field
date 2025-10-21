import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfViewerPage extends StatelessWidget {
  final String pdfUrl;
  const PdfViewerPage({super.key, required this.pdfUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Receipt")),
      body: SizedBox.expand(
        child: SfPdfViewer.network(
          pdfUrl,
          canShowScrollHead: true,      // optional: show scroll handle
          canShowPaginationDialog: true, // optional: allow jump to page
        ),
      ),
    );
  }
}
