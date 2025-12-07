// lib/view/widget/country

import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/model/model.dart';

class CountrySearchDelegate extends SearchDelegate<Country?> {
  final HomeViewModel homeViewModel;

  CountrySearchDelegate(this.homeViewModel);

  @override
  List<Widget>? buildActions(BuildContext context) {
    final canSearch = query.length >= 3;

    return [
      IconButton(
        icon: Icon(
          Icons.search,
          color: canSearch ? Colors.blue : Colors.grey,
        ),
        onPressed: canSearch
            ? () {
                homeViewModel.searchCountries(query: query);
                showResults(context);
              }
            : null,
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.length >= 3) {
      Future.microtask(() {
        homeViewModel.searchCountries(query: query);
      });
    }

    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        if (vm.countryList.status == Status.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (vm.countryList.status == Status.error) {
          return Center(child: Text(vm.countryList.message ?? 'Error'));
        }

        final countries = vm.countryList.data ?? [];
        if (countries.isEmpty) {
          return const Center(child: Text("Negara tidak ditemukan"));
        }

        return ListView.builder(
          itemCount: countries.length,
          itemBuilder: (context, index) {
            final country = countries[index];
            return ListTile(
              title: Text(country.name ?? '-'),
              subtitle: Text("Code: ${country.id}"),
              onTap: () => close(context, country),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(15),
      child: Text("Enter at least 3 letters to search"),
    );
  }
}

