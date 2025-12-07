part of 'pages.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  void _showDetailBottomSheet(BuildContext context, var costData) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BottomSheetsCost(
          cost: costData,
          onClose: () {
            Navigator.pop(context);
          },
        );
      },
    );
  }

  late HomeViewModel homeViewModel;
  final weightController = TextEditingController();

  final List<String> courierOptions = ["jne", "pos", "tiki", "lion", "sicepat"];
  String selectedCourier = "jne";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedProvinceDestinationId;
  int? selectedCityDestinationId;

  @override
  void initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);

    if (homeViewModel.provinceList.status == Status.notStarted) {
      homeViewModel.loadProvinceList(); // ✅ FIXED
    }
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Card(
                color: Colors.white,
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      // =======================
                      // KURIR + BERAT (unchanged)
                      // =======================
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
                                  items: courierOptions.map((c) {
                                    return DropdownMenuItem(
                                      value: c,
                                      child: Text(c.toUpperCase()),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setState(
                                    () => selectedCourier = v ?? "jne",
                                  ),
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

                      // =======================
                      // ORIGIN SECTION
                      // =======================
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Origin",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          // Province Origin
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.provinceList.status == Status.loading) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (vm.provinceList.status == Status.error) {
                                  return Text(
                                    vm.provinceList.message ?? "Error",
                                    style: const TextStyle(color: Colors.red),
                                  );
                                }

                                final provinces = vm.provinceList.data ?? [];

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceOriginId,
                                  hint: const Text("Pilih provinsi"),
                                  items: provinces
                                      .map(
                                        (p) => DropdownMenuItem<int>(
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
                                      vm.loadOriginCities(newId); // ✅ FIXED
                                    }
                                  },
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 15),

                          // City Origin
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final status = vm.originCityList.status;
                                final cities = vm.originCityList.data ?? [];

                                final validValue =
                                    cities.any(
                                      (c) => c.id == selectedCityOriginId,
                                    )
                                    ? selectedCityOriginId
                                    : null;

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: validValue,
                                  hint: status == Status.notStarted
                                      ? const Text("Pilih provinsi dulu")
                                      : const Text("Pilih kota"),
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem<int>(
                                          value: c.id,
                                          child: Text(c.name ?? ""),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedCityOriginId = newId;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // =======================
                      // DESTINATION SECTION
                      // =======================
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Destination",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          // Province Destination
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final provinces = vm.provinceList.data ?? [];

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceDestinationId,
                                  hint: const Text("Pilih provinsi"),
                                  items: provinces
                                      .map(
                                        (p) => DropdownMenuItem<int>(
                                          value: p.id,
                                          child: Text(p.name ?? ""),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedProvinceDestinationId = newId;
                                      selectedCityDestinationId = null;
                                    });

                                    if (newId != null) {
                                      vm.loadDestinationCities(
                                        newId,
                                      ); // ✅ FIXED
                                    }
                                  },
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 15),

                          // City Destination
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final status = vm.destinationCityList.status;
                                final cities =
                                    vm.destinationCityList.data ?? [];

                                final validValue =
                                    cities.any(
                                      (c) => c.id == selectedCityDestinationId,
                                    )
                                    ? selectedCityDestinationId
                                    : null;

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: validValue,
                                  hint: status == Status.notStarted
                                      ? const Text("Pilih provinsi dulu")
                                      : const Text("Pilih kota"),
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem<int>(
                                          value: c.id,
                                          child: Text(c.name ?? ""),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedCityDestinationId = newId;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // =======================
                      // BUTTON (unchanged)
                      // =======================
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedCityOriginId != null &&
                                selectedCityDestinationId != null &&
                                weightController.text.isNotEmpty) {
                              final weight =
                                  int.tryParse(weightController.text) ?? 0;

                              if (weight <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Berat harus lebih dari 0"),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                                return;
                              }

                              homeViewModel.checkDomesticCost(
                                selectedCityOriginId.toString(),
                                "city",
                                selectedCityDestinationId.toString(),
                                "city",
                                weight,
                                selectedCourier,
                              );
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
                            "Hitung Ongkir",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // =======================
              // RESULT LIST (unchanged)
              // =======================
              Card(
                color: Colors.blue[50],
                elevation: 2,
                child: Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    switch (vm.domesticCostList.status) {
                      case Status.loading:
                        return const Padding(
                          padding: EdgeInsets.all(15),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.black,
                            ),
                          ),
                        );

                      case Status.error:
                        return Padding(
                          padding: const EdgeInsets.all(15),
                          child: Text(
                            vm.domesticCostList.message ?? "Error",
                            style: const TextStyle(color: Colors.red),
                          ),
                        );

                      case Status.completed:
                        final data = vm.domesticCostList.data;
                        if (data == null || data.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(15),
                            child: Center(
                              child: Text("Tidak ada data ongkir."),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: data.length,
                          itemBuilder: (context, index) {
                            final cost = data[index];
                            return InkWell(
                              onTap: () =>
                                  _showDetailBottomSheet(context, cost),
                              child: CardCost(cost),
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

        // =======================
        // LOADING OVERLAY
        // =======================
        Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            return vm.isLoading
                ? Container(
                    color: Colors.black38,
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
