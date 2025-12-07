part of 'widgets.dart';

class BottomSheetsCost extends StatelessWidget {
  final dynamic cost;
  final VoidCallback onClose;

  const BottomSheetsCost({
    super.key,
    required this.cost,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ================================
          // TOP ROW: ICON CIRCLE + JNE + CTC + CLOSE BUTTON
          // ================================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.lightBlue[100],
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_shipping,
                  color: Colors.blue,
                  size: 28,
                ),
              ),

              const SizedBox(width: 12),

              // ========== JNE + CTC COLUMN ==========
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "JNE",
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cost.code?.toUpperCase() ?? "CTC",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // ========== CLOSE BUTTON ==========
              GestureDetector(
                onTap: onClose,
                child: const Icon(
                  Icons.close,
                  size: 26,
                  color: Colors.black54,
                ),
              )
            ],
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 15),

          // ======================================
          //          UPDATED DETAIL LIST
          // ======================================

          _buildDetailRow("Nama Kurir", "JNE"),
          const SizedBox(height: 12),

          _buildDetailRow("Kode", cost.code ?? "-"),
          const SizedBox(height: 12),

          _buildDetailRow("Layanan", cost.service ?? "-"),
          const SizedBox(height: 12),

          _buildDetailRow("Deskripsi Biaya", cost.description ?? "-"),
          const SizedBox(height: 12),

          _buildDetailRow("Estimasi Pengiriman", "${cost.etd} Hari"),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // DETAIL ROW WIDGET
  Widget _buildDetailRow(
    String label,
    String value, {
    bool isBoldValue = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
