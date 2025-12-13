import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:famap/famap.dart';
import 'hooks/use_debounce.dart';

/// 搜索地址页面
class SearchAddressPage extends HookWidget {
  const SearchAddressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final searchQuery = useState<String>('');
    final selectedCity = useState<String>('深圳');
    final searchResults = useState<List<Poi>>([]);
    final isSearching = useState<bool>(false);

    // 执行 POI 搜索
    void performSearch(String query) {
      if (query.isEmpty) {
        searchResults.value = [];
        return;
      }

      isSearching.value = true;

      // 调用 POI 关键字搜索 API
      debugPrint('searchPoiByKeyword: $query, ${selectedCity.value}');
      Famap.searchPoiByKeyword(keyword: query, city: selectedCity.value, page: 1, pageSize: 20)
          .then((result) {
            isSearching.value = false;
            if (result != null) {
              searchResults.value = result.pois;
            } else {
              searchResults.value = [];
            }
          })
          .catchError((error) {
            isSearching.value = false;
            searchResults.value = [];
            debugPrint('POI search error: $error');

            // 显示错误提示
            if (error.toString().contains('10021') || error.toString().contains('CUQPS_HAS_EXCEEDED_THE_LIMIT')) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('请求过于频繁，请稍后再试'), duration: Duration(seconds: 2)));
              }
            }
          });
    }

    // 使用防抖 hook，延迟 300ms 执行搜索
    final debouncedSearch = useDebounce(() => performSearch(searchQuery.value), duration: const Duration(milliseconds: 800));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '搜索地址',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 搜索栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                // 城市选择
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('城市选择功能待实现')));
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selectedCity.value,
                        style: const TextStyle(fontSize: 15, color: Color(0xFF191919), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF191919)),
                    ],
                  ),
                ),
                // 分隔线
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: const Color(0xFFE5E5E5),
                ),
                // 搜索输入框
                Expanded(
                  child: TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: '请输入地址',
                      hintStyle: TextStyle(fontSize: 15, color: Color(0xFF969C9B)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 15, color: Color(0xFF191919)),
                    onChanged: (value) {
                      searchQuery.value = value;
                      // 使用防抖函数，用户停止输入 300ms 后再执行搜索
                      debouncedSearch();
                    },
                  ),
                ),
              ],
            ),
          ),
          // 提示横幅
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFFF5F5F5),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Color(0xFF969C9B)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('请选择精确的收货地址,如1号楼、A座', style: TextStyle(fontSize: 12, color: Color(0xFF969C9B))),
                ),
              ],
            ),
          ),
          // 搜索结果列表
          Expanded(
            child: isSearching.value
                ? const Center(child: CircularProgressIndicator())
                : searchQuery.value.isEmpty
                ? const Center(
                    child: Text('请输入搜索关键词', style: TextStyle(fontSize: 14, color: Color(0xFF969C9B))),
                  )
                : searchResults.value.isEmpty
                ? const Center(
                    child: Text('暂无搜索结果', style: TextStyle(fontSize: 14, color: Color(0xFF969C9B))),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: searchResults.value.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                    itemBuilder: (context, index) {
                      final poi = searchResults.value[index];
                      return InkWell(
                        onTap: () {
                          // 返回选中的 POI
                          Navigator.of(context).pop(poi);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on, size: 20, color: Color(0xFF969C9B)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      poi.name,
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
                                    ),
                                    if (poi.address != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        poi.address!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12, color: Color(0xFF969C9B)),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
