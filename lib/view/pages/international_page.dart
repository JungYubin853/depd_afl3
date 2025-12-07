part of 'pages.dart';

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  late HomeViewModel homeViewModel;

  final weightController = TextEditingController();

  // Selected International Country
  String? selectedCountryId;
  String? selectedCountryName;

  final List<String> courierOptions = ["jne", "pos", "tiki", "lion", "sicepat"];
  String selectedCourier = "jne";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;

  @override
  void initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.loadProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  // =============================
  // BOTTOM SHEET
  // =============================
  void _showDetailBottomSheet(BuildContext context, dynamic costData) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                "${costData.name} - ${costData.service}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),
              Text("Deskripsi : ${costData.description ?? '-'}"),
              const SizedBox(height: 6),
              Text("Estimasi : ${costData.etd ?? '-'} hari"),
              const SizedBox(height: 6),
              Text("Biaya : Rp ${costData.cost}"),

              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Search country
  void _openCountrySearch() async {
    final result = await showSearch(
      context: context,
      delegate: CountrySearchDelegate(homeViewModel),
    );

    if (result != null) {
      setState(() {
        selectedCountryId = result.id;
        selectedCountryName = result.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Card(
                elevation: 2,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      // ============================
                      // COURIER + WEIGHT
                      // ============================
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Kurir",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                DropdownButton<String>(
                                  isExpanded: true,
                                  value: selectedCourier,
                                  items: courierOptions
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c.toUpperCase()),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => selectedCourier = v ?? "jne"),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Berat (gr)",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: weightController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: "Berat (gr)",
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ============================
                      // ORIGIN (INDONESIA)
                      // ============================
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Origin (Indonesia)",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final provinces = vm.provinceList.data ?? [];

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceOriginId,
                                  hint: const Text("Pilih provinsi"),
                                  items: provinces
                                      .map(
                                        (p) => DropdownMenuItem(
                                          value: p.id,
                                          child: Text(p.name ?? ""),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedProvinceOriginId = newId;
                                      selectedCityOriginId = null;
                                    });

                                    if (newId != null) {
                                      vm.loadOriginCities(newId);
                                    }
                                  },
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final cities = vm.originCityList.data ?? [];

                                final validValue =
                                    cities.any((c) => c.id == selectedCityOriginId)
                                        ? selectedCityOriginId
                                        : null;

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: validValue,
                                  hint: const Text("Pilih kota"),
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c.id,
                                          child: Text(c.name ?? ""),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) =>
                                      setState(() => selectedCityOriginId = newId),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ============================
                      // DESTINATION INTERNATIONAL
                      // ============================
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Destination (International)",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      InkWell(
                        onTap: _openCountrySearch,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                selectedCountryName ?? "Pilih Negara",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: selectedCountryName != null
                                      ? Colors.black
                                      : Colors.grey[600],
                                ),
                              ),
                              const Icon(Icons.search, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ============================
                      // BUTTON CEK ONGKIR
                      // ============================
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedCityOriginId != null &&
                                selectedCountryId != null &&
                                weightController.text.isNotEmpty) {
                              final weight =
                                  int.tryParse(weightController.text) ?? 0;

                              homeViewModel.checkInternationalCost(
                                selectedCityOriginId.toString(),
                                selectedCountryId!,
                                weight,
                                selectedCourier,
                              );

                              FocusScope.of(context).unfocus();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Lengkapi semua field!"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.all(15),
                          ),
                          child: const Text(
                            "Cek Ongkir Internasional",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // ============================
              // RESULTS LIST
              // ============================
              Card(
                elevation: 2,
                color: Colors.blue[50],
                child: Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    switch (vm.internationalCostList.status) {
                      case Status.loading:
                        return const Padding(
                          padding: EdgeInsets.all(15),
                          child: Center(child: CircularProgressIndicator()),
                        );

                      case Status.error:
                        return Padding(
                          padding: const EdgeInsets.all(15),
                          child: Center(
                            child: Text(
                              vm.internationalCostList.message ??
                                  "Terjadi Kesalahan",
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );

                      case Status.completed:
                        final costs = vm.internationalCostList.data ?? [];
                        if (costs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(15),
                            child: Center(
                              child: Text("Tidak ada data ongkir tersedia."),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: costs.length,
                          itemBuilder: (context, index) {
                            final costData = costs[index];
                            return InkWell(
                              onTap: null,
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              child: CardCostI(costData),
                            );
                          },
                        );

                      default:
                        return const SizedBox.shrink();
                    }
                  },
                ),
              ),
            ],
          ),
        ),

        Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            return vm.isLoading
                ? Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                : const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}
