import 'package:flutter/material.dart';
import 'package:strinkit/common/app_colors.dart';
import 'package:strinkit/common/common_background.dart';

import 'package:strinkit/model/project_model.dart';
import '../../config/endpoints.dart';
import '../../core/widgets/project_tile.dart';
import '../../http/api_client.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _ProjectsScreen();
}

class _ProjectsScreen extends State<ProjectsScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  List<Project> items = [];
  bool isLoading = false;
  bool hasMore = true;
  Map<String, dynamic> filters = {
    "filters": {"title": ""},
  };

  int page = 1;
  final int limit = 10;

  @override
  void initState() {
    super.initState();
    loadData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        loadData();
      }
    });
  }

  Future<void> loadData({bool refresh = false}) async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    if (refresh) {
      page = 1;
      hasMore = true;
      items.clear();
    }

    print(filters);

    final response = await ApiClient.request(
      context: context,
      endpoint: APIs.GET_PROJECTS,
      method: "POST",
      body: filters,
      auth: true,
      showLoader: page == 1 && !refresh, // ✅ only first page
    );

    if (response == null || response['status'] != 'SUCCESS') {
      setState(() => isLoading = false);
      return;
    }

    final List records = response['data'] ?? [];

    final List<Project> fetchedItems = records
        .map<Project>((e) => Project.fromJson(e))
        .toList();

    setState(() {
      // if (fetchedItems.length < limit) {
      //   hasMore = false; // ✅ stop pagination
      // } else {
      //   page++; // ✅ next page
      // }
      //
      items.addAll(fetchedItems);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonBackground(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // 🔍 Search field
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search Projects',
                      hintStyle: const TextStyle(color: Colors.grey),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.grey,
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.grey,
                          width: 1.5,
                        ),
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      // Apply button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            filters["filters"]["title"] = searchController.text
                                .trim();
                            loadData(refresh: true);

                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            "Apply",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Clear button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            searchController.clear();
                            filters["filters"]["title"] = "";
                            loadData(refresh: true);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.grey),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            "Clear",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 🔹 List section
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => loadData(refresh: true),
              child: isLoading
                  ? const SizedBox(
                      height: 25,
                      width: 25,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.grey,
                      ),
                    )
                  : items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 150),
                        Center(
                          child: Text(
                            "No data found",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: items.length + (hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < items.length) {
                          return ProjectTile(item: items[index]);
                        }
                        return const SizedBox.shrink();
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
